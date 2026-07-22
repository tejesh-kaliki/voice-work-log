import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'log_entry.dart';
import 'voice_api.dart';

part 'log_store.g.dart';

/// The signed-in user's notes (today and historical), newest first, backed by
/// the server. Loads once per session; mutations optimistically update local
/// state after the backend confirms.
@Riverpod(keepAlive: true)
class LogStore extends _$LogStore {
  @override
  Future<List<LogEntry>> build() => ref.read(voiceApiProvider).listNotes();

  /// Inserts a freshly-created note (e.g. right after a successful transcribe).
  void add(LogEntry entry) {
    state = AsyncData([entry, ...state.valueOrNull ?? []]);
  }

  Future<void> updateTranscript(String id, String transcript) async {
    final updated = await ref.read(voiceApiProvider).updateNote(id, transcript);
    state = AsyncData([
      for (final e in state.valueOrNull ?? <LogEntry>[])
        if (e.id == id) updated else e,
    ]);
  }

  Future<void> remove(String id) async {
    await ref.read(voiceApiProvider).deleteNote(id);
    state = AsyncData([
      for (final e in state.valueOrNull ?? <LogEntry>[])
        if (e.id != id) e,
    ]);
  }
}
