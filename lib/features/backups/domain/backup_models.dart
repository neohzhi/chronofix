class BackupEntry {
  const BackupEntry({
    this.id,
    required this.sessionId,
    required this.filePath,
    required this.originalTimestampMs,
    required this.newTimestampMs,
    required this.operationType,
    required this.operationDateMs,
    required this.originalSizeBytes,
    this.savedSizeBytes,
    this.restored = false,
    this.exifBackup,
  });

  final int? id;
  final String sessionId;
  final String filePath;
  final int originalTimestampMs;
  final int newTimestampMs;
  final String operationType;
  final int operationDateMs;

  /// File size before the save.
  final int originalSizeBytes;

  /// File size after it, which Undo compares. `null` if the save never
  /// finished, and then nothing is compared.
  final int? savedSizeBytes;

  /// Already put back by Undo.
  final bool restored;

  /// JSON of the tags as they were before writing; `null` if EXIF was untouched.
  final String? exifBackup;

  DateTime get originalTimestamp =>
      DateTime.fromMillisecondsSinceEpoch(originalTimestampMs);
  DateTime get newTimestamp =>
      DateTime.fromMillisecondsSinceEpoch(newTimestampMs);
  DateTime get operationDate =>
      DateTime.fromMillisecondsSinceEpoch(operationDateMs);

  BackupEntry copyWith({int? id, int? savedSizeBytes, bool? restored}) =>
      BackupEntry(
        id: id ?? this.id,
        sessionId: sessionId,
        filePath: filePath,
        originalTimestampMs: originalTimestampMs,
        newTimestampMs: newTimestampMs,
        operationType: operationType,
        operationDateMs: operationDateMs,
        originalSizeBytes: originalSizeBytes,
        savedSizeBytes: savedSizeBytes ?? this.savedSizeBytes,
        restored: restored ?? this.restored,
        exifBackup: exifBackup,
      );
}

class BackupSessionSummary {
  const BackupSessionSummary({
    required this.sessionId,
    required this.operationType,
    required this.operationDateMs,
    required this.fileCount,
    this.restoredCount = 0,
  });

  final String sessionId;
  final String operationType;
  final int operationDateMs;
  final int fileCount;
  final int restoredCount;

  /// Files Undo can still act on.
  int get pendingCount => fileCount - restoredCount;
  bool get isRestored => pendingCount <= 0;

  DateTime get operationDate =>
      DateTime.fromMillisecondsSinceEpoch(operationDateMs);
}
