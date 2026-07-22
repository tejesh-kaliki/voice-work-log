// Package voice handles capturing a spoken work-log note: it accepts an audio
// upload, transcribes it via a self-hosted speaches server, and persists it as
// a voice note owned by the caller. CRUD over those notes (list/update/delete)
// lives here too; day-level summarization is layered on in a later step.
package voice

import (
	"net/http"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	openapi_types "github.com/oapi-codegen/runtime/types"

	voice_gen "github.com/tejesh-kaliki/vocie-work-log/backend/gen/api/voice"
	"github.com/tejesh-kaliki/vocie-work-log/backend/internal/config"
	"github.com/tejesh-kaliki/vocie-work-log/backend/internal/database"
)

// Service implements the generated voice ServerInterface.
type Service struct {
	speaches *SpeachesClient
	store    Store
}

// compile-time check that Service satisfies the generated contract.
var _ voice_gen.ServerInterface = (*Service)(nil)

// New builds the voice service from config and the shared store.
func New(cfg config.SpeachesConfig, store Store) *Service {
	return &Service{speaches: NewSpeachesClient(cfg.BaseURL, cfg.Model), store: store}
}

// Register mounts the generated voice routes on the given gin router group,
// applying middlewares (e.g. the auth package's ScopeAuth) so the OpenAPI
// `security` block on every operation is enforced.
func (s *Service) Register(r gin.IRouter, middlewares ...gin.HandlerFunc) {
	genMiddlewares := make([]voice_gen.MiddlewareFunc, len(middlewares))
	for i, m := range middlewares {
		genMiddlewares[i] = voice_gen.MiddlewareFunc(m)
	}
	voice_gen.RegisterHandlersWithOptions(r, s, voice_gen.GinServerOptions{
		Middlewares: genMiddlewares,
	})
}

// userID reads the id ScopeAuth stored on the context (set from the JWT
// subject) and parses it as a UUID. Every handler here runs behind bearerAuth,
// so this is only absent/invalid if the token claims are malformed.
func userID(c *gin.Context) (uuid.UUID, bool) {
	raw, ok := c.Get("user_id")
	if !ok {
		c.JSON(http.StatusUnauthorized, voice_gen.Error{Error: "missing user"})
		return uuid.UUID{}, false
	}
	id, err := uuid.Parse(raw.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, voice_gen.Error{Error: "invalid user"})
		return uuid.UUID{}, false
	}
	return id, true
}

func toAPINote(n database.VoiceNote) voice_gen.VoiceNote {
	return voice_gen.VoiceNote{
		Id:         openapi_types.UUID(n.ID),
		Transcript: n.Transcript,
		CapturedAt: n.CapturedAt,
		CreatedAt:  n.CreatedAt,
		UpdatedAt:  n.UpdatedAt,
	}
}

// TranscribeVoice reads an "audio" multipart file, transcribes it, and
// persists the result as a voice note owned by the caller.
func (s *Service) TranscribeVoice(c *gin.Context) {
	uid, ok := userID(c)
	if !ok {
		return
	}

	fileHeader, err := c.FormFile("audio")
	if err != nil {
		c.JSON(http.StatusBadRequest, voice_gen.Error{Error: "missing 'audio' file in multipart form"})
		return
	}

	file, err := fileHeader.Open()
	if err != nil {
		c.JSON(http.StatusBadRequest, voice_gen.Error{Error: "could not read uploaded audio"})
		return
	}
	defer file.Close()

	model := c.PostForm("model") // optional override; empty uses server default

	capturedAt := time.Now().UTC()
	if raw := c.PostForm("captured_at"); raw != "" {
		parsed, err := time.Parse(time.RFC3339, raw)
		if err != nil {
			c.JSON(http.StatusBadRequest, voice_gen.Error{Error: "captured_at must be RFC3339"})
			return
		}
		capturedAt = parsed
	}

	transcript, err := s.speaches.Transcribe(c.Request.Context(), fileHeader.Filename, file, model)
	if err != nil {
		c.JSON(http.StatusBadGateway, voice_gen.Error{Error: "transcription failed: " + err.Error()})
		return
	}

	note, err := s.store.CreateVoiceNote(c.Request.Context(), database.CreateVoiceNoteParams{
		UserID:     uid,
		Transcript: transcript,
		CapturedAt: capturedAt,
	})
	if err != nil {
		c.JSON(http.StatusBadGateway, voice_gen.Error{Error: "could not save note: " + err.Error()})
		return
	}

	c.JSON(http.StatusOK, toAPINote(note))
}

// ListVoiceNotes returns every note owned by the caller, newest first.
func (s *Service) ListVoiceNotes(c *gin.Context) {
	uid, ok := userID(c)
	if !ok {
		return
	}

	notes, err := s.store.ListVoiceNotes(c.Request.Context(), uid)
	if err != nil {
		c.JSON(http.StatusBadGateway, voice_gen.Error{Error: "could not load notes: " + err.Error()})
		return
	}

	out := make([]voice_gen.VoiceNote, len(notes))
	for i, n := range notes {
		out[i] = toAPINote(n)
	}
	c.JSON(http.StatusOK, gin.H{"notes": out})
}

// UpdateVoiceNote lets the caller manually override a note's transcript.
func (s *Service) UpdateVoiceNote(c *gin.Context, noteId openapi_types.UUID) {
	uid, ok := userID(c)
	if !ok {
		return
	}

	var req voice_gen.UpdateVoiceNoteRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, voice_gen.Error{Error: "invalid JSON body"})
		return
	}
	if strings.TrimSpace(req.Transcript) == "" {
		c.JSON(http.StatusBadRequest, voice_gen.Error{Error: "transcript is required"})
		return
	}

	note, err := s.store.UpdateVoiceNoteTranscript(c.Request.Context(), database.UpdateVoiceNoteTranscriptParams{
		ID:         uuid.UUID(noteId),
		UserID:     uid,
		Transcript: req.Transcript,
	})
	if err != nil {
		c.JSON(http.StatusNotFound, voice_gen.Error{Error: "note not found"})
		return
	}

	c.JSON(http.StatusOK, toAPINote(note))
}

// DeleteVoiceNote removes a note owned by the caller.
func (s *Service) DeleteVoiceNote(c *gin.Context, noteId openapi_types.UUID) {
	uid, ok := userID(c)
	if !ok {
		return
	}

	rows, err := s.store.DeleteVoiceNote(c.Request.Context(), uuid.UUID(noteId), uid)
	if err != nil || rows == 0 {
		c.JSON(http.StatusNotFound, voice_gen.Error{Error: "note not found"})
		return
	}

	c.Status(http.StatusNoContent)
}
