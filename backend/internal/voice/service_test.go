package voice

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"

	"github.com/tejesh-kaliki/voice-work-log/backend/internal/config"
	"github.com/tejesh-kaliki/voice-work-log/backend/internal/database"
)

func init() { gin.SetMode(gin.TestMode) }

var testUserID = uuid.MustParse("11111111-1111-1111-1111-111111111111")

// fakeStore is an in-memory Store so these tests don't need a real Postgres
// instance; internal/auth's tests hit a real DB, but the voice handlers here
// only need CRUD behaviour wired up correctly, not SQL correctness.
type fakeStore struct {
	notes map[uuid.UUID]database.VoiceNote
}

func newFakeStore() *fakeStore { return &fakeStore{notes: map[uuid.UUID]database.VoiceNote{}} }

func (f *fakeStore) CreateVoiceNote(_ context.Context, arg database.CreateVoiceNoteParams) (database.VoiceNote, error) {
	n := database.VoiceNote{
		ID:         uuid.New(),
		UserID:     arg.UserID,
		Transcript: arg.Transcript,
		CapturedAt: arg.CapturedAt,
		CreatedAt:  time.Now(),
		UpdatedAt:  time.Now(),
	}
	f.notes[n.ID] = n
	return n, nil
}

func (f *fakeStore) ListVoiceNotes(_ context.Context, userID uuid.UUID) ([]database.VoiceNote, error) {
	var out []database.VoiceNote
	for _, n := range f.notes {
		if n.UserID == userID {
			out = append(out, n)
		}
	}
	return out, nil
}

func (f *fakeStore) GetVoiceNote(_ context.Context, id uuid.UUID, userID uuid.UUID) (database.VoiceNote, error) {
	n, ok := f.notes[id]
	if !ok || n.UserID != userID {
		return database.VoiceNote{}, errNotFound
	}
	return n, nil
}

func (f *fakeStore) UpdateVoiceNoteTranscript(_ context.Context, arg database.UpdateVoiceNoteTranscriptParams) (database.VoiceNote, error) {
	n, ok := f.notes[arg.ID]
	if !ok || n.UserID != arg.UserID {
		return database.VoiceNote{}, errNotFound
	}
	n.Transcript = arg.Transcript
	n.UpdatedAt = time.Now()
	f.notes[n.ID] = n
	return n, nil
}

func (f *fakeStore) DeleteVoiceNote(_ context.Context, id uuid.UUID, userID uuid.UUID) (int64, error) {
	n, ok := f.notes[id]
	if !ok || n.UserID != userID {
		return 0, nil
	}
	delete(f.notes, id)
	return 1, nil
}

var errNotFound = errors.New("not found")

// newRouter wires the voice service against a service pointed at speachesURL,
// with a stub middleware standing in for auth.ScopeAuth (which sets user_id
// from the JWT in production).
func newRouter(speachesURL string, store Store) *gin.Engine {
	r := gin.New()
	stubAuth := func(c *gin.Context) { c.Set("user_id", testUserID.String()) }
	New(config.SpeachesConfig{BaseURL: speachesURL, Model: "test-model"}, store).Register(r, stubAuth)
	return r
}

// audioRequest builds a multipart POST to /voice/transcribe.
func audioRequest(t *testing.T, fieldName, filename, content string) *http.Request {
	t.Helper()
	var body bytes.Buffer
	mw := multipart.NewWriter(&body)
	part, err := mw.CreateFormFile(fieldName, filename)
	if err != nil {
		t.Fatal(err)
	}
	part.Write([]byte(content))
	mw.Close()

	req := httptest.NewRequest(http.MethodPost, "/voice/transcribe", &body)
	req.Header.Set("Content-Type", mw.FormDataContentType())
	return req
}

func TestTranscribeVoice(t *testing.T) {
	t.Run("success", func(t *testing.T) {
		var gotModel, gotFile string
		speaches := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if r.URL.Path != "/v1/audio/transcriptions" {
				t.Errorf("unexpected path %s", r.URL.Path)
			}
			r.ParseMultipartForm(1 << 20)
			gotModel = r.FormValue("model")
			f, _, _ := r.FormFile("file")
			b, _ := io.ReadAll(f)
			gotFile = string(b)
			json.NewEncoder(w).Encode(map[string]string{"text": "  hello world  "})
		}))
		defer speaches.Close()

		w := httptest.NewRecorder()
		newRouter(speaches.URL, newFakeStore()).ServeHTTP(w, audioRequest(t, "audio", "note.wav", "AUDIOBYTES"))

		if w.Code != http.StatusOK {
			t.Fatalf("status = %d, body = %s", w.Code, w.Body.String())
		}
		var resp struct {
			ID         string `json:"id"`
			Transcript string `json:"transcript"`
		}
		json.Unmarshal(w.Body.Bytes(), &resp)
		if resp.Transcript != "hello world" {
			t.Errorf("transcript = %q, want trimmed 'hello world'", resp.Transcript)
		}
		if resp.ID == "" {
			t.Error("expected a persisted note id")
		}
		if gotModel != "test-model" {
			t.Errorf("forwarded model = %q, want default 'test-model'", gotModel)
		}
		if gotFile != "AUDIOBYTES" {
			t.Errorf("forwarded file = %q, want 'AUDIOBYTES'", gotFile)
		}
	})

	t.Run("validation_missing_audio", func(t *testing.T) {
		w := httptest.NewRecorder()
		// Wrong field name -> no "audio" file present.
		newRouter("http://unused", newFakeStore()).ServeHTTP(w, audioRequest(t, "wrongfield", "note.wav", "x"))
		if w.Code != http.StatusBadRequest {
			t.Fatalf("status = %d, want 400", w.Code)
		}
	})

	t.Run("bad_gateway_when_speaches_errors", func(t *testing.T) {
		speaches := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			http.Error(w, "model not loaded", http.StatusInternalServerError)
		}))
		defer speaches.Close()

		w := httptest.NewRecorder()
		newRouter(speaches.URL, newFakeStore()).ServeHTTP(w, audioRequest(t, "audio", "note.wav", "x"))
		if w.Code != http.StatusBadGateway {
			t.Fatalf("status = %d, want 502", w.Code)
		}
		if !strings.Contains(w.Body.String(), "transcription failed") {
			t.Errorf("body = %s, want error message", w.Body.String())
		}
	})
}

func TestVoiceNotesCRUD(t *testing.T) {
	store := newFakeStore()
	note, err := store.CreateVoiceNote(context.Background(), database.CreateVoiceNoteParams{
		UserID:     testUserID,
		Transcript: "fixed the login bug",
		CapturedAt: time.Now(),
	})
	if err != nil {
		t.Fatal(err)
	}
	router := newRouter("http://unused", store)

	t.Run("list", func(t *testing.T) {
		w := httptest.NewRecorder()
		router.ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/voice/notes", nil))
		if w.Code != http.StatusOK {
			t.Fatalf("status = %d, body = %s", w.Code, w.Body.String())
		}
		var resp struct {
			Notes []struct {
				ID string `json:"id"`
			} `json:"notes"`
		}
		json.Unmarshal(w.Body.Bytes(), &resp)
		if len(resp.Notes) != 1 || resp.Notes[0].ID != note.ID.String() {
			t.Errorf("got %+v, want the one seeded note", resp)
		}
	})

	t.Run("update", func(t *testing.T) {
		w := httptest.NewRecorder()
		req := httptest.NewRequest(http.MethodPatch, "/voice/notes/"+note.ID.String(),
			strings.NewReader(`{"transcript":"fixed the signup bug"}`))
		req.Header.Set("Content-Type", "application/json")
		router.ServeHTTP(w, req)
		if w.Code != http.StatusOK {
			t.Fatalf("status = %d, body = %s", w.Code, w.Body.String())
		}
		var resp struct {
			Transcript string `json:"transcript"`
		}
		json.Unmarshal(w.Body.Bytes(), &resp)
		if resp.Transcript != "fixed the signup bug" {
			t.Errorf("transcript = %q, want override to stick", resp.Transcript)
		}
	})

	t.Run("update_missing", func(t *testing.T) {
		w := httptest.NewRecorder()
		req := httptest.NewRequest(http.MethodPatch, "/voice/notes/"+uuid.NewString(),
			strings.NewReader(`{"transcript":"x"}`))
		req.Header.Set("Content-Type", "application/json")
		router.ServeHTTP(w, req)
		if w.Code != http.StatusNotFound {
			t.Fatalf("status = %d, want 404", w.Code)
		}
	})

	t.Run("delete", func(t *testing.T) {
		w := httptest.NewRecorder()
		router.ServeHTTP(w, httptest.NewRequest(http.MethodDelete, "/voice/notes/"+note.ID.String(), nil))
		if w.Code != http.StatusNoContent {
			t.Fatalf("status = %d, want 204", w.Code)
		}

		w = httptest.NewRecorder()
		router.ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/voice/notes", nil))
		var resp struct {
			Notes []any `json:"notes"`
		}
		json.Unmarshal(w.Body.Bytes(), &resp)
		if len(resp.Notes) != 0 {
			t.Errorf("expected the note to be gone, got %+v", resp.Notes)
		}
	})
}

func TestNewSpeachesClientTrimsSuffix(t *testing.T) {
	c := NewSpeachesClient("http://host:8000/v1/", "m")
	if c.baseURL != "http://host:8000" {
		t.Errorf("baseURL = %q, want trailing /v1 and slash trimmed", c.baseURL)
	}
}
