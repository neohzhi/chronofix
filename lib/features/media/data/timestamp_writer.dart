import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'package:chronofix/core/date/date_validator.dart';
import 'package:chronofix/core/job/cancellation_token.dart';
import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/features/activity/domain/log_entry.dart';
import 'package:chronofix/features/backups/data/backup_repository.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';
import 'package:chronofix/features/media/data/mp4_dates.dart';
import 'package:chronofix/features/media/domain/exif_tags.dart';
import 'package:chronofix/features/media/domain/fix_batch_result.dart';
import 'package:chronofix/features/media/domain/media_item.dart';

final timestampWriterProvider = Provider<TimestampWriter>(
  (ref) => TimestampWriter(
    ref.watch(backupRepositoryProvider),
    ref.watch(mediaPlatformProvider),
  ),
);

/// One planned change to one file.
class _Change {
  const _Change(this.path, this.time, {this.item, this.exifRestore});

  final String path;
  final DateTime time;

  /// Set when applying.
  final MediaItem? item;

  /// Set when restoring a file whose EXIF had been changed.
  final Map<String, String?>? exifRestore;
}

/// The only class that changes files. Used for both apply and restore.
class TimestampWriter {
  const TimestampWriter(this._backups, this._platform);

  final BackupRepository _backups;
  final MediaPlatform _platform;

  /// Each file is backed up before it is changed, with per-file error isolation.
  Future<FixBatchResult> apply(
    List<MediaItem> items, {
    required String operationType,
    required bool createBackup,
    required bool writeExif,
    required bool exifIsUtc,
    required CancellationToken cancelToken,
    void Function(int done, int total)? onProgress,
    void Function(LogEntry entry)? onLog,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final useExif = writeExif && _platform.canWriteExif;
    return _run(
      [
        for (final i in items)
          if (i.canApply(writeExif: useExif))
            _Change(i.path, i.proposedDate!, item: i),
      ],
      sessionId: createBackup ? 'session_$now' : null,
      operationType: operationType,
      operationDateMs: now,
      writeExif: useExif,
      exifIsUtc: exifIsUtc,
      cancelToken: cancelToken,
      onProgress: onProgress,
      onLog: onLog,
    );
  }

  Future<FixBatchResult> restore(
    String sessionId, {
    required CancellationToken cancelToken,
    void Function(int done, int total)? onProgress,
    void Function(LogEntry entry)? onLog,
  }) async {
    final entries = await _backups.entriesForSession(sessionId);
    return _run(
      [
        for (final e in entries)
          _Change(
            e.filePath,
            e.originalTimestamp,
            exifRestore: switch (e.exifBackup) {
              final json? => (jsonDecode(json) as Map<String, dynamic>).map(
                (key, value) => MapEntry(key, value as String?),
              ),
              null => null,
            },
          ),
      ],
      cancelToken: cancelToken,
      onProgress: onProgress,
      onLog: onLog,
    );
  }

  /// Backup key for a video header snapshot, stored beside photo tags.
  static const _videoKey = 'mp4Header';

  Future<void> _writeTags(String path, Map<String, String?> tags) {
    final video = tags[_videoKey];
    return video == null
        ? _platform.writeExif(path, tags)
        : Mp4Dates.write(File(path), video);
  }

  Future<FixBatchResult> _run(
    List<_Change> changes, {
    required CancellationToken cancelToken,
    String? sessionId,
    String operationType = '',
    int operationDateMs = 0,
    bool writeExif = false,
    bool exifIsUtc = false,
    void Function(int done, int total)? onProgress,
    void Function(LogEntry entry)? onLog,
  }) async {
    final written = <String, DateTime>{};
    final exifWritten = <String>{};
    final errors = <String>[];
    var cancelled = false;

    void log(LogLevel level, String message, [String? path]) => onLog?.call(
      LogEntry(
        timestamp: DateTime.now(),
        level: level,
        message: message,
        filePath: path,
      ),
    );

    for (var i = 0; i < changes.length; i++) {
      if (cancelToken.isCancelled) {
        cancelled = true;
        log(LogLevel.warning, 'Cancelled after ${written.length} file(s).');
        break;
      }
      onProgress?.call(i + 1, changes.length);
      final change = changes[i];
      final name = p.basename(change.path);
      final file = File(change.path);
      DateTime? original;
      int? backupId;
      // Tags to put back if a later step fails.
      Map<String, String?>? previousTags;
      try {
        if (!await file.exists()) {
          throw const FileSystemException('File no longer exists');
        }
        original = await file.lastModified();

        final item = change.item;
        var tags = change.exifRestore;
        var existing = const <String, String?>{};
        if (item != null &&
            writeExif &&
            item.needsExif &&
            item.supportsVideoDate) {
          final plan = await Mp4Dates.plan(
            file,
            change.time,
            onlyMissing: !item.isManualEdit,
          );
          if (plan != null) {
            tags = {_videoKey: plan.after};
            existing = {_videoKey: plan.before};
          } else {
            log(
              LogLevel.warning,
              '$name: video header left as is.',
              change.path,
            );
          }
        } else if (item != null && writeExif && item.needsExif) {
          existing = await _platform.readExif(change.path);
          final planned = exifTagsFor(
            change.time,
            existing: existing,
            onlyMissing: !item.isManualEdit,
            asUtc: exifIsUtc,
          );
          if (planned.isNotEmpty) tags = planned;
        }

        if (item != null && sessionId != null) {
          backupId = await _backups.insertEntry(
            BackupEntry(
              sessionId: sessionId,
              filePath: change.path,
              originalTimestampMs: original.millisecondsSinceEpoch,
              newTimestampMs: change.time.millisecondsSinceEpoch,
              operationType: operationType,
              operationDateMs: operationDateMs,
              exifBackup: tags == null
                  ? null
                  : jsonEncode({for (final k in tags.keys) k: existing[k]}),
            ),
          );
        }

        if (tags != null) {
          if (item != null) {
            previousTags = {for (final k in tags.keys) k: existing[k]};
          }
          await _writeTags(change.path, tags);
          exifWritten.add(change.path);
        }
        // Last, because rewriting EXIF resets the modified time.
        await file.setLastModified(change.time);
        written[change.path] = change.time;
        log(
          LogLevel.success,
          '$name → ${DateValidator.formatExif(change.time)}',
          change.path,
        );
      } catch (e) {
        var message = 'Failed $name: $e';
        try {
          if (previousTags != null) {
            await _writeTags(change.path, previousTags);
            await file.setLastModified(original!);
          }
          exifWritten.remove(change.path);
          // An unchanged file must not leave a rollback record behind.
          if (backupId != null) await _backups.deleteEntry(backupId);
        } catch (cleanupError) {
          // The backup record stays so the file can still be restored.
          message = '$message (rollback incomplete: $cleanupError)';
        }
        errors.add(message);
        log(LogLevel.error, message, change.path);
      }
    }

    return FixBatchResult(
      sessionId: written.isEmpty ? null : sessionId,
      totalAttempted: changes.length,
      written: written,
      exifWritten: exifWritten,
      cancelled: cancelled,
      errors: errors,
    );
  }
}
