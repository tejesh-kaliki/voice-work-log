-- +goose Up
CREATE TABLE voice_notes (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    transcript   TEXT NOT NULL,
    captured_at  TIMESTAMPTZ NOT NULL,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_voice_notes_user_captured ON voice_notes (user_id, captured_at DESC);

-- +goose Down
DROP TABLE voice_notes;
