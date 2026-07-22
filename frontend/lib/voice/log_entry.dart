/// A single captured work-log note, persisted server-side.
class LogEntry {
  const LogEntry({
    required this.id,
    required this.capturedAt,
    required this.transcript,
  });

  final String id;

  /// When the note was actually spoken (recording start time).
  final DateTime capturedAt;
  final String transcript;

  LogEntry copyWith({String? transcript}) => LogEntry(
        id: id,
        capturedAt: capturedAt,
        transcript: transcript ?? this.transcript,
      );
}
