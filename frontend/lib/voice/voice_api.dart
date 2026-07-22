import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_api_client/export.dart';

import '../api/rest_client_provider.dart';
import 'log_entry.dart';

part 'voice_api.g.dart';

/// Thrown when transcription fails so the UI can surface a readable message.
class TranscriptionException implements Exception {
  TranscriptionException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Thrown when a note update/delete/list call fails.
class NoteException implements Exception {
  NoteException(this.message);
  final String message;
  @override
  String toString() => message;
}

// The backend always stores/returns capturedAt in UTC; DateTime.parse gives
// back a UTC-flagged DateTime, so every display (time-of-day, day grouping)
// needs .toLocal() once here rather than remembering it at every call site.
LogEntry _toEntry(VoiceNote n) =>
    LogEntry(id: n.id, capturedAt: n.capturedAt.toLocal(), transcript: n.transcript);

/// Talks to the backend voice endpoints via the generated, auth-aware
/// RestClient, so every call carries the signed-in user's bearer token.
class VoiceApi {
  VoiceApi(this._client);
  final VoiceOtherClient _client;

  /// Uploads the clip at [audioPath], recorded at [capturedAt], and returns
  /// the persisted note.
  Future<LogEntry> transcribe(String audioPath, {required DateTime capturedAt}) async {
    try {
      final note = await _client.transcribeVoice(
        audio: File(audioPath),
        // DateTime.toIso8601String() omits the offset entirely for local
        // times (not valid RFC3339, which the backend requires), so convert
        // to UTC first — that always serializes with a trailing "Z".
        capturedAt: capturedAt.toUtc(),
        // STT can take a while; be patient before declaring the server down.
        options: RequestOptions(path: '/voice/transcribe', receiveTimeout: const Duration(seconds: 120)),
      );
      return _toEntry(note);
    } on DioException catch (e) {
      throw TranscriptionException(_serverError(e) ?? 'Transcription server unreachable');
    }
  }

  /// Fetches every note owned by the caller (today and historical), newest first.
  Future<List<LogEntry>> listNotes() async {
    try {
      final res = await _client.listVoiceNotes();
      return res.notes.map(_toEntry).toList();
    } on DioException catch (e) {
      throw NoteException(_serverError(e) ?? 'Could not load notes');
    }
  }

  /// Manually overrides a note's transcript.
  Future<LogEntry> updateNote(String id, String transcript) async {
    try {
      final note = await _client.updateVoiceNote(
        noteId: id,
        body: UpdateVoiceNoteRequest(transcript: transcript),
      );
      return _toEntry(note);
    } on DioException catch (e) {
      throw NoteException(_serverError(e) ?? 'Could not update note');
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _client.deleteVoiceNote(noteId: id);
    } on DioException catch (e) {
      throw NoteException(_serverError(e) ?? 'Could not delete note');
    }
  }

  String? _serverError(DioException e) =>
      (e.response?.data is Map) ? (e.response!.data as Map)['error'] as String? : null;
}

@Riverpod(keepAlive: true)
VoiceApi voiceApi(Ref ref) => VoiceApi(ref.watch(restClientProvider).voiceOther);
