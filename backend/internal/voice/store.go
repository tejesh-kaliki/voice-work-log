package voice

import (
	"context"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/tejesh-kaliki/voice-work-log/backend/internal/database"
)

// Store is the persistence seam for the voice domain, mirroring the pattern in
// internal/auth/store.go: a hand-written interface narrowed to the queries
// this domain uses, so the service depends on behaviour rather than the
// generated struct.
type Store interface {
	// CreateVoiceNote — sql/queries/voice.sql
	CreateVoiceNote(ctx context.Context, arg database.CreateVoiceNoteParams) (database.VoiceNote, error)
	// ListVoiceNotes — sql/queries/voice.sql
	ListVoiceNotes(ctx context.Context, userID uuid.UUID) ([]database.VoiceNote, error)
	// GetVoiceNote — sql/queries/voice.sql (2 params -> positional)
	GetVoiceNote(ctx context.Context, iD uuid.UUID, userID uuid.UUID) (database.VoiceNote, error)
	// UpdateVoiceNoteTranscript — sql/queries/voice.sql
	UpdateVoiceNoteTranscript(ctx context.Context, arg database.UpdateVoiceNoteTranscriptParams) (database.VoiceNote, error)
	// DeleteVoiceNote — sql/queries/voice.sql (2 params -> positional)
	DeleteVoiceNote(ctx context.Context, iD uuid.UUID, userID uuid.UUID) (int64, error)
}

// Compile-time assertion that the generated Queries satisfies Store.
var _ Store = (*database.Queries)(nil)

// NewStore returns a Postgres-backed Store over the shared pool.
func NewStore(pool *pgxpool.Pool) Store { return database.New(pool) }
