// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_voice_note_request.freezed.dart';
part 'update_voice_note_request.g.dart';

@Freezed()
abstract class UpdateVoiceNoteRequest with _$UpdateVoiceNoteRequest {
  const factory UpdateVoiceNoteRequest({
    required String transcript,
  }) = _UpdateVoiceNoteRequest;
  
  factory UpdateVoiceNoteRequest.fromJson(Map<String, Object?> json) => _$UpdateVoiceNoteRequestFromJson(json);
}
