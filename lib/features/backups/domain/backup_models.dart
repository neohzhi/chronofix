class BackupEntry {
  const BackupEntry({
    this.id,
    required this.sessionId,
    required this.filePath,
    required this.originalTimestampMs,
    required this.newTimestampMs,
    required this.operationType,
    required this.operationDateMs,
    this.exifDateTime,
    this.exifDateTimeOriginal,
    this.exifDateTimeDigitized,
    this.exifBackup,
  });

  final int? id;
  final String sessionId;
  final String filePath;
  final int originalTimestampMs;
  final int newTimestampMs;
  final String operationType;
  final int operationDateMs;
  final String? exifDateTime;
  final String? exifDateTimeOriginal;
  final String? exifDateTimeDigitized;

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
    'exifDateTime': exifDateTime,
    'exifDateTimeOriginal': exifDateTimeOriginal,
    'exifDateTimeDigitized': exifDateTimeDigitized,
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
    exifDateTime: map['exifDateTime'] as String?,
    exifDateTimeOriginal: map['exifDateTimeOriginal'] as String?,
    exifDateTimeDigitized: map['exifDateTimeDigitized'] as String?,
    exifBackup: map['exifBackup'] as String?,
  );
}

class BackupSessionSummary {
  const BackupSessionSummary({
    required this.sessionId,
    required this.operationType,
    required this.operationDateMs,
    required this.fileCount,
  });

  final String sessionId;
  final String operationType;
  final int operationDateMs;
  final int fileCount;

  DateTime get operationDate =>
      DateTime.fromMillisecondsSinceEpoch(operationDateMs);
}
