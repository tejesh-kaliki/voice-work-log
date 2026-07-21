/// A single captured work-log note.
///
/// For this step the entry holds only the raw transcript; the LLM-extracted
/// summary/tag and backend persistence are layered on later.
class LogEntry {
  const LogEntry({required this.capturedAt, required this.transcript});

  /// Client-side capture time (not from any model).
  final DateTime capturedAt;
  final String transcript;
}
