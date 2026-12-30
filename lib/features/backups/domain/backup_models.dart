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

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'sessionId': sessionId,
    'filePath': filePath,
    'originalTimestamp': originalTimestampMs,
    'newTimestamp': newTimestampMs,
    'operationType': operationType,
    'operationDate': operationDateMs,
    'originalSize': originalSizeBytes,
    'savedSize': savedSizeBytes,
    'restored': restored ? 1 : 0,
    'exifBackup': exifBackup,
  };

  factory BackupEntry.fromMap(Map<String, Object?> map) => BackupEntry(
    id: map['id'] as int?,
    sessionId: map['sessionId'] as String? ?? '',
    filePath: map['filePath'] as String? ?? '',
    originalTimestampMs: (map['originalTimestamp'] as num?)?.toInt() ?? 0,
    newTimestampMs: (map['newTimestamp'] as num?)?.toInt() ?? 0,
    operationType: map['operationType'] as String? ?? 'unknown',
    operationDateMs: (map['operationDate'] as num?)?.toInt() ?? 0,
    originalSizeBytes: (map['originalSize'] as num?)?.toInt() ?? 0,
    savedSizeBytes: (map['savedSize'] as num?)?.toInt(),
    restored: map['restored'] == 1,
    exifBackup: map['exifBackup'] as String?,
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
