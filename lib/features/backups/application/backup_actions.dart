import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/core/job/job_controller.dart';
import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/features/activity/application/activity_log.dart';
import 'package:chronofix/features/backups/application/backup_sessions.dart';
import 'package:chronofix/features/backups/data/backup_repository.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/data/timestamp_writer.dart';
import 'package:chronofix/features/media/domain/fix_batch_result.dart';

final backupActionsProvider = Provider<BackupActions>(BackupActions.new);

class BackupActions {
  const BackupActions(this._ref);

  final Ref _ref;

  Future<FixBatchResult?> restore(String sessionId) async {
    final result = await _ref.read(jobProvider.notifier).run(
      'Restoring backup…',
      (token, onProgress) async {
        final result = await _ref
            .read(timestampWriterProvider)
            .restore(
              sessionId,
              cancelToken: token,
              onProgress: onProgress,
              onLog: _ref.read(activityLogProvider.notifier).add,
            );
        await _ref
            .read(mediaPlatformProvider)
            .refreshGallery(result.written.keys.toList());
        _ref.invalidate(backupSessionsProvider);
        return result;
      },
    );
    // The loaded list would otherwise still show the undone dates.
    if (result != null) {
      await _ref.read(mediaQueueProvider.notifier).rescan();
    }
    return result;
  }

  Future<void> delete(String sessionId) async {
    await _ref.read(backupRepositoryProvider).deleteSession(sessionId);
    _ref.invalidate(backupSessionsProvider);
  }
}
