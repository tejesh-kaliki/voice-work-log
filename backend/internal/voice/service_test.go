package voice

import (
	"bytes"
	"encoding/json"
	"io"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/gin-gonic/gin"

	"github.com/tejesh-kaliki/vocie-work-log/backend/internal/config"
)

func init() { gin.SetMode(gin.TestMode) }

// newRouter wires the voice service against a service pointed at speachesURL.
func newRouter(speachesURL string) *gin.Engine {
	r := gin.New()
	New(config.SpeachesConfig{BaseURL: speachesURL, Model: "test-model"}).Register(r)
	return r
}

// audioRequest builds a multipart POST to /v1/voice/transcribe.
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

	req := httptest.NewRequest(http.MethodPost, "/v1/voice/transcribe", &body)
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
		newRouter(speaches.URL).ServeHTTP(w, audioRequest(t, "audio", "note.wav", "AUDIOBYTES"))

		if w.Code != http.StatusOK {
			t.Fatalf("status = %d, body = %s", w.Code, w.Body.String())
		}
		var resp struct {
			Transcript string `json:"transcript"`
		}
		json.Unmarshal(w.Body.Bytes(), &resp)
		if resp.Transcript != "hello world" {
			t.Errorf("transcript = %q, want trimmed 'hello world'", resp.Transcript)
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
		newRouter("http://unused").ServeHTTP(w, audioRequest(t, "wrongfield", "note.wav", "x"))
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
		newRouter(speaches.URL).ServeHTTP(w, audioRequest(t, "audio", "note.wav", "x"))
		if w.Code != http.StatusBadGateway {
			t.Fatalf("status = %d, want 502", w.Code)
		}
		if !strings.Contains(w.Body.String(), "transcription failed") {
			t.Errorf("body = %s, want error message", w.Body.String())
		}
	})
}

func TestNewSpeachesClientTrimsSuffix(t *testing.T) {
	c := NewSpeachesClient("http://host:8000/v1/", "m")
	if c.baseURL != "http://host:8000" {
		t.Errorf("baseURL = %q, want trailing /v1 and slash trimmed", c.baseURL)
	}
}
