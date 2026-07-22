-- name: CreateVoiceNote :one
INSERT INTO voice_notes (user_id, transcript, captured_at)
VALUES ($1, $2, $3)
RETURNING *;

-- name: ListVoiceNotes :many
SELECT * FROM voice_notes WHERE user_id = $1 ORDER BY captured_at DESC;

-- name: GetVoiceNote :one
SELECT * FROM voice_notes WHERE id = $1 AND user_id = $2;

-- name: UpdateVoiceNoteTranscript :one
UPDATE voice_notes SET transcript = $3, updated_at = now()
WHERE id = $1 AND user_id = $2
RETURNING *;

-- name: DeleteVoiceNote :execrows
DELETE FROM voice_notes WHERE id = $1 AND user_id = $2;
