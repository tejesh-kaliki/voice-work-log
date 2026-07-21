// Package voice handles capturing a spoken work-log note: it accepts an audio
// upload and transcribes it via a self-hosted speaches server. Structured
// extraction (LLM) and persistence are layered on in later steps.
package voice

import (
	"net/http"

	"github.com/gin-gonic/gin"

	voice_gen "github.com/tejesh-kaliki/vocie-work-log/backend/gen/api/voice"
	"github.com/tejesh-kaliki/vocie-work-log/backend/internal/config"
)

// Service implements the generated voice ServerInterface.
type Service struct {
	speaches *SpeachesClient
}

// compile-time check that Service satisfies the generated contract.
var _ voice_gen.ServerInterface = (*Service)(nil)

// New builds the voice service from config.
func New(cfg config.SpeachesConfig) *Service {
	return &Service{speaches: NewSpeachesClient(cfg.BaseURL, cfg.Model)}
}

// Register mounts the generated voice routes on the given gin router.
func (s *Service) Register(r gin.IRouter) {
	voice_gen.RegisterHandlers(r, s)
}

// TranscribeVoice reads an "audio" multipart file and returns its transcript.
func (s *Service) TranscribeVoice(c *gin.Context) {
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

	transcript, err := s.speaches.Transcribe(c.Request.Context(), fileHeader.Filename, file, model)
	if err != nil {
		c.JSON(http.StatusBadGateway, voice_gen.Error{Error: "transcription failed: " + err.Error()})
		return
	}

	c.JSON(http.StatusOK, voice_gen.TranscriptionResult{Transcript: transcript})
}
