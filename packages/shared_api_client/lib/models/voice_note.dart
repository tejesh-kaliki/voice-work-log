// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_note.freezed.dart';
part 'voice_note.g.dart';

@Freezed()
abstract class VoiceNote with _$VoiceNote {
  const factory VoiceNote({
    required String id,

    /// The plain-text transcript of the audio.
    required String transcript,

    /// When the note was actually spoken.
    @JsonKey(name: 'captured_at')
    required DateTime capturedAt,
    @JsonKey(name: 'created_at')
    required DateTime createdAt,
    @JsonKey(name: 'updated_at')
    required DateTime updatedAt,
  }) = _VoiceNote;
  
  factory VoiceNote.fromJson(Map<String, Object?> json) => _$VoiceNoteFromJson(json);
}
