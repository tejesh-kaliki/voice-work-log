// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/get_voice_notes_response.dart';
import '../models/update_voice_note_request.dart';
import '../models/voice_note.dart';

part 'voice_other_client.g.dart';

@RestApi()
abstract class VoiceOtherClient {
  factory VoiceOtherClient(Dio dio, {String? baseUrl}) = _VoiceOtherClient;

  /// Transcribe an audio recording via the configured speaches server and persist it as a voice note owned by the caller.
  ///
  /// [audio] - The recorded audio file (e.g. wav/webm/m4a).
  ///
  /// [model] - Optional STT model id override. Defaults to the server's configured speaches model when omitted.
  ///
  /// [capturedAt] - When the note was actually spoken (e.g. recording start time), set by the client. Defaults to server receive time when omitted.
  @MultiPart()
  @POST('/voice/transcribe')
  Future<VoiceNote> transcribeVoice({
    @Part(name: 'audio') required File audio,
    @Part(name: 'model') String? model,
    @Part(name: 'captured_at') DateTime? capturedAt,
    @DioOptions() RequestOptions? options,
  });

  /// List all of the caller's voice notes (today and historical), newest first.
  @GET('/voice/notes')
  Future<GetVoiceNotesResponse> listVoiceNotes({
    @DioOptions() RequestOptions? options,
  });

  /// Manually override a note's transcript.
  @PATCH('/voice/notes/{noteId}')
  Future<VoiceNote> updateVoiceNote({
    @Path('noteId') required String noteId,
    @Body() required UpdateVoiceNoteRequest body,
    @DioOptions() RequestOptions? options,
  });

  /// Delete a note.
  @DELETE('/voice/notes/{noteId}')
  Future<void> deleteVoiceNote({
    @Path('noteId') required String noteId,
    @DioOptions() RequestOptions? options,
  });
}
