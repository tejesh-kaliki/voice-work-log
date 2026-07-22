// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'voice_note.dart';

part 'get_voice_notes_response.freezed.dart';
part 'get_voice_notes_response.g.dart';

@Freezed()
abstract class GetVoiceNotesResponse with _$GetVoiceNotesResponse {
  const factory GetVoiceNotesResponse({
    required List<VoiceNote> notes,
  }) = _GetVoiceNotesResponse;
  
  factory GetVoiceNotesResponse.fromJson(Map<String, Object?> json) => _$GetVoiceNotesResponseFromJson(json);
}
