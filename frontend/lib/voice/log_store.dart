import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'log_entry.dart';

part 'log_store.g.dart';

/// In-memory list of this session's captured notes, newest first.
///
/// Persistence to the backend is a later step; for now entries live only while
/// the app is running.
@Riverpod(keepAlive: true)
class LogStore extends _$LogStore {
  @override
  List<LogEntry> build() => const [];

  void add(LogEntry entry) => state = [entry, ...state];
}
