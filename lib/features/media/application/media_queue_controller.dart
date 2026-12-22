import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/core/job/job_controller.dart';
import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/features/activity/application/activity_log.dart';
import 'package:chronofix/features/activity/domain/log_entry.dart';
import 'package:chronofix/features/backups/application/backup_sessions.dart';
import 'package:chronofix/features/media/data/media_scanner.dart';
import 'package:chronofix/features/media/data/timestamp_writer.dart';
import 'package:chronofix/features/media/domain/date_edit.dart';
import 'package:chronofix/features/media/domain/date_status.dart';
import 'package:chronofix/features/media/domain/fix_batch_result.dart';
import 'package:chronofix/features/media/domain/fix_strategy.dart';
import 'package:chronofix/features/media/domain/media_item.dart';
import 'package:chronofix/features/patterns/application/patterns_controller.dart';
import 'package:chronofix/features/settings/application/settings_controller.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';

class MediaQueue {
  const MediaQueue({
    this.items = const [],
    this.strategy = FixStrategy.metadataThenFilename,
    this.root,
    this.error,
  });

  final List<MediaItem> items;
  final FixStrategy strategy;

  /// The scanned folder.
  final String? root;
  final String? error;

  /// Hand-set dates that reading the folder again would lose.
  bool get hasUnsavedEdits => items.any(
    (i) =>
        i.isManualEdit && (i.selected || i.status != ItemStatus.alreadyMatched),
  );

  int get selectedCount => items.where((i) => i.selected).length;
  int countOf(ItemStatus status) =>
      items.where((i) => i.status == status).length;

  MediaQueue withItems(List<MediaItem> items) =>
      MediaQueue(items: items, strategy: strategy, root: root, error: error);

  MediaQueue withError(String? error) =>
      MediaQueue(items: items, strategy: strategy, root: root, error: error);
}

final mediaQueueProvider = NotifierProvider<MediaQueueController, MediaQueue>(
  MediaQueueController.new,
);

class MediaQueueController extends Notifier<MediaQueue> {
  bool _picking = false;

  @override
  MediaQueue build() => const MediaQueue();

  JobController get _job => ref.read(jobProvider.notifier);
  ActivityLog get _log => ref.read(activityLogProvider.notifier);

  void dismissError() => state = state.withError(null);

  /// Returns `true` when a new set of files was loaded.
  Future<bool> pickFolder(FixStrategy strategy) => _guard(() async {
    final root = await FilePicker.getDirectoryPath(
      dialogTitle: 'Select media folder',
    );
    if (root == null || root.isEmpty) return false;
    return _load(root, strategy);
  });

  /// Reads the same folder again, for example with another date source.
  Future<bool> rescan([FixStrategy? strategy]) => _guard(() async {
    final root = state.root;
    if (root == null) return false;
    return _load(root, strategy ?? state.strategy);
  });

  Future<bool> _guard(Future<bool> Function() scan) async {
    if (_picking || ref.read(jobProvider) != null) return false;
    _picking = true;
    dismissError();
    try {
      return await scan();
    } catch (e) {
      state = state.withError('Scan failed: $e');
      _log.write(LogLevel.error, 'Scan failed: $e');
      return false;
    } finally {
      _picking = false;
    }
  }

  Future<bool> _load(String root, FixStrategy strategy) async {
    final loaded = await _job.run('Reading files…', (token, onProgress) async {
      final scanner = ref.read(mediaScannerProvider);
      final paths = await scanner.collectMediaPaths(root, cancelToken: token);
      if (token.isCancelled) return false;
      if (paths.isEmpty) {
        state = state.withError('No photos or videos in that folder.');
        return false;
      }
      final items = await scanner.scanFiles(
        paths,
        root: root,
        strategy: strategy,
        settings: ref.read(settingsProvider),
        patterns: ref.read(patternsProvider),
        cancelToken: token,
        onProgress: onProgress,
      );
      state = MediaQueue(
        items: items,
        strategy: strategy,
        root: root,
        error: token.isCancelled
            ? 'Stopped early: read ${items.length} of ${paths.length} files.'
            : null,
      );
      _log.write(
        LogLevel.info,
        'Read ${items.length} file(s): ${strategy.label}.',
      );
      return true;
    });
    return loaded ?? false;
  }

  void toggleSelection(String path) => _map(
    (i) => i.path == path && i.isSelectable
        ? i.copyWith(selected: !i.selected)
        : i,
  );

  /// Selects only clean items; warnings stay opt-in.
  void selectReady() =>
      _map((i) => i.copyWith(selected: i.status == ItemStatus.ready));

  void selectAll() => _map((i) => i.copyWith(selected: i.isSelectable));

  void clearSelection() => _map((i) => i.copyWith(selected: false));

  /// Stages [edit] on the selected files, or only on [onlyPath].
  void stage(DateEdit edit, {String? onlyPath}) {
    bool isTarget(MediaItem i) =>
        i.isSelectable && (onlyPath == null ? i.selected : i.path == onlyPath);
    final targets = state.items.where(isTarget).toList();
    final dates = edit.apply([
      for (final i in targets) i.proposedDate ?? i.fileModified,
    ]);
    final next = {
      for (var n = 0; n < targets.length; n++) targets[n].path: dates[n],
    };
    final source = edit is Shift || edit is MoveEarliestTo
        ? DateSource.batchShift
        : DateSource.manual;
    _map((i) {
      final date = next[i.path];
      return date == null
          ? i
          : _propose(i, date, source).copyWith(selected: true);
    });
  }

  /// Stages each file's own modified date, to be saved inside the photo.
  void stageFileDates() => _map(
    (i) => i.selected && i.supportsExif
        ? _propose(i, i.fileModified, DateSource.fileModified)
        : i,
  );

  Future<FixBatchResult?> applySelected() async {
    final queue = state;
    final settings = ref.read(settingsProvider);
    return _job.run('Saving dates…', (token, onProgress) async {
      final result = await ref
          .read(timestampWriterProvider)
          .apply(
            queue.items,
            operationType: queue.strategy.name,
            createBackup: settings.createBackupBeforeApply,
            writeExif: settings.writeExif,
            exifIsUtc: settings.timezoneMode == TimezoneMode.utc,
            cancelToken: token,
            onProgress: onProgress,
            onLog: _log.add,
          );
      // Only files that were really written change state.
      _markWritten(result);
      await ref
          .read(mediaPlatformProvider)
          .refreshGallery(result.written.keys.toList());
      ref.invalidate(backupSessionsProvider);
      return result;
    });
  }

  void _markWritten(FixBatchResult result) => _map((i) {
    final modified = result.written[i.path];
    if (modified == null) return i;
    return i.copyWith(
      fileModified: modified,
      exifDateTimeOriginal: result.exifWritten.contains(i.path)
          ? i.proposedDate
          : null,
      status: ItemStatus.alreadyMatched,
      selected: false,
    );
  });

  MediaItem _propose(MediaItem item, DateTime date, DateSource source) {
    final evaluation = evaluateDate(
      date,
      item.fileModified,
      ref.read(settingsProvider),
    );
    return item.copyWith(
      proposedDate: date,
      dateSource: source,
      status: evaluation.status,
      warnings: evaluation.warnings,
    );
  }

  void _map(MediaItem Function(MediaItem item) change) =>
      state = state.withItems([for (final i in state.items) change(i)]);
}

/// Files the Apply button would change.
final applicableCountProvider = Provider<int>((ref) {
  final writeExif =
      ref.watch(settingsProvider.select((s) => s.writeExif)) &&
      ref.watch(mediaPlatformProvider).canWriteExif;
  return ref
      .watch(mediaQueueProvider)
      .items
      .where((i) => i.canApply(writeExif: writeExif))
      .length;
});
