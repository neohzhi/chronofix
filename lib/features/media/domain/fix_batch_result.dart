class FixBatchResult {
  const FixBatchResult({
    required this.sessionId,
    required this.totalAttempted,
    required this.written,
    required this.exifWritten,
    required this.cancelled,
    required this.errors,
    this.skipped = const [],
  });

  final String? sessionId;
  final int totalAttempted;

  /// New modified time of every file that was actually changed.
  final Map<String, DateTime> written;
  final bool cancelled;

  /// Files whose embedded photo date was also changed.
  final Set<String> exifWritten;
  final List<String> errors;

  /// Files Undo left alone because they changed after the save.
  final List<String> skipped;

  int get updated => written.length;
  int get failed => errors.length;
}
