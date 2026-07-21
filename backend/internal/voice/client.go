package voice

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"mime/multipart"
	"net/http"
	"strings"
	"time"
)

// SpeachesClient talks to a self-hosted speaches server (OpenAI-compatible STT).
type SpeachesClient struct {
	baseURL      string
	defaultModel string
	http         *http.Client
}

// NewSpeachesClient builds a client for the speaches server at baseURL. The
// trailing slash (and any accidental /v1 suffix) is trimmed so callers can pass
// either "http://host:8000" or "http://host:8000/".
func NewSpeachesClient(baseURL, defaultModel string) *SpeachesClient {
	baseURL = strings.TrimRight(baseURL, "/")
	baseURL = strings.TrimSuffix(baseURL, "/v1")
	return &SpeachesClient{
		baseURL:      baseURL,
		defaultModel: defaultModel,
		// STT can take a while for longer clips; keep a generous timeout.
		http: &http.Client{Timeout: 120 * time.Second},
	}
}

// transcriptionResponse mirrors the OpenAI /v1/audio/transcriptions JSON shape.
type transcriptionResponse struct {
	Text string `json:"text"`
}

// Transcribe uploads audio (filename is used only for the multipart part) to the
// speaches server and returns the plain-text transcript. When model is empty the
// client's default model is used.
func (c *SpeachesClient) Transcribe(ctx context.Context, filename string, audio io.Reader, model string) (string, error) {
	if model == "" {
		model = c.defaultModel
	}

	var body bytes.Buffer
	mw := multipart.NewWriter(&body)
	part, err := mw.CreateFormFile("file", filename)
	if err != nil {
		return "", fmt.Errorf("build multipart: %w", err)
	}
	if _, err := io.Copy(part, audio); err != nil {
		return "", fmt.Errorf("copy audio: %w", err)
	}
	if err := mw.WriteField("model", model); err != nil {
		return "", fmt.Errorf("write model field: %w", err)
	}
	if err := mw.Close(); err != nil {
		return "", fmt.Errorf("close multipart: %w", err)
	}

	url := c.baseURL + "/v1/audio/transcriptions"
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, url, &body)
	if err != nil {
		return "", fmt.Errorf("build request: %w", err)
	}
	req.Header.Set("Content-Type", mw.FormDataContentType())

	resp, err := c.http.Do(req)
	if err != nil {
		return "", fmt.Errorf("call speaches: %w", err)
	}
	defer resp.Body.Close()

	respBody, _ := io.ReadAll(io.LimitReader(resp.Body, 1<<20))
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("speaches returned %d: %s", resp.StatusCode, strings.TrimSpace(string(respBody)))
	}

	var parsed transcriptionResponse
	if err := json.Unmarshal(respBody, &parsed); err != nil {
		return "", fmt.Errorf("decode speaches response: %w", err)
	}
	return strings.TrimSpace(parsed.Text), nil
}
