import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import 'package:chronofix/core/job/job_controller.dart';
import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/features/activity/application/activity_log.dart';
import 'package:chronofix/features/activity/domain/log_entry.dart';
import 'package:chronofix/features/backups/application/backup_sessions.dart';
import 'package:chronofix/features/media/application/preview_filter.dart';
import 'package:chronofix/features/media/data/media_scanner.dart';
import 'package:chronofix/features/media/data/ordered_copy.dart';
import 'package:chronofix/features/media/data/timestamp_writer.dart';
import 'package:chronofix/features/media/domain/date_edit.dart';
import 'package:chronofix/features/media/domain/date_status.dart';
import 'package:chronofix/features/media/domain/fix_batch_result.dart';
import 'package:chronofix/features/media/domain/fix_strategy.dart';
import 'package:chronofix/features/media/domain/folder_path.dart';
import 'package:chronofix/features/media/domain/media_item.dart';
import 'package:chronofix/features/media/domain/ordered_folder.dart';
import 'package:chronofix/features/media/domain/scan_key.dart';
import 'package:chronofix/features/patterns/application/patterns_controller.dart';
import 'package:chronofix/features/settings/application/settings_controller.dart';

class MediaQueue {
  const MediaQueue({
    this.items = const [],
    this.strategy = FixStrategy.metadataThenFilename,
    this.root,
    this.error,
    this.scanKey,
  });

  final List<MediaItem> items;
  final FixStrategy strategy;

  /// The scanned folder.
  final String? root;
  final String? error;

  /// What the list was read with, from `scanKeyFor`.
  final String? scanKey;

  /// Hand-set dates that reading the folder again would lose.
  bool get hasUnsavedEdits => items.any(
    (i) =>
        i.isManualEdit && (i.selected || i.status != ItemStatus.alreadyMatched),
  );

  /// Copies are ordered by the dates on disk, which these do not have yet.
  static bool needsSaveBeforeCopy(Iterable<MediaItem> files) =>
      files.any((i) => i.isManualEdit && i.status != ItemStatus.alreadyMatched);

  /// What a filter shows. Bulk actions never reach past it.
  List<MediaItem> shownBy(ItemStatus? status) => status == null
      ? items
      : [
          for (final i in items)
            if (i.status == status) i,
        ];
  int countOf(ItemStatus status) =>
      items.where((i) => i.status == status).length;

  MediaQueue withItems(List<MediaItem> items) => MediaQueue(
    items: items,
    strategy: strategy,
    root: root,
    error: error,
    scanKey: scanKey,
  );

  MediaQueue withError(String? error) => MediaQueue(
    items: items,
    strategy: strategy,
    root: root,
    error: error,
    scanKey: scanKey,
  );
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
    final uri = await FilePicker.pickDirectory(
      dialogTitle: 'Select media folder',
    );
    if (uri == null) return false;
    final root = folderPathFromUri(
      uri,
      primaryRoot: uri.isScheme('file')
          ? ''
          : await ref.read(mediaPlatformProvider).storageRoot(),
    );
    if (root == null) {
      state = state.withError('Cannot edit that folder. Try another.');
      return false;
    }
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
      // Read once, so a change made during the scan is noticed afterwards.
      final settings = ref.read(settingsProvider);
      final patterns = ref.read(patternsProvider);
      final items = await scanner.scanFiles(
        paths,
        root: root,
        strategy: strategy,
        settings: settings,
        patterns: patterns,
        cancelToken: token,
        onProgress: onProgress,
      );
      // A filter left from another folder could hide everything.
      if (root != state.root) _showAll();
      state = MediaQueue(
        items: items,
        strategy: strategy,
        root: root,
        error: token.isCancelled
            ? 'Stopped early: read ${items.length} of ${paths.length} files.'
            : null,
        scanKey: scanKeyFor(settings, patterns, strategy),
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

  List<MediaItem> get _shown =>
      state.shownBy(ref.read(previewQueryProvider).status);

  void selectAll() => _mapShown((i) => i.copyWith(selected: i.isSelectable));

  void clearSelection() => _mapShown((i) => i.copyWith(selected: false));

  void _mapShown(MediaItem Function(MediaItem item) change) {
    final paths = {for (final i in _shown) i.path};
    _map((i) => paths.contains(i.path) ? change(i) : i);
  }

  /// Staged files can change status, so show them all for review.
  void _showAll() =>
      ref.read(previewQueryProvider.notifier).set(PreviewFilter.all);

  /// Stages [edit] on the selected files, or only on [onlyPath].
  void stage(DateEdit edit, {String? onlyPath}) {
    bool isTarget(MediaItem i) =>
        i.isSelectable && (onlyPath == null ? i.selected : i.path == onlyPath);
    final targets = (onlyPath == null ? _shown : state.items)
        .where(isTarget)
        .toList();
    final dates = edit.apply([
      for (final i in targets) i.proposedDate ?? i.fileModified,
    ]);
    final next = {
      for (var n = 0; n < targets.length; n++) targets[n].path: dates[n],
    };
    final source = edit is Shift || edit is MoveEarliestTo
        ? DateSource.batchShift
        : DateSource.manual;
    _showAll();
    _map((i) {
      final date = next[i.path];
      return date == null
          ? i
          : _propose(i, date, source).copyWith(selected: true);
    });
  }

  /// Stages each file's own modified date, to be saved inside the photo.
  void stageFileDates() {
    _mapShown(
      (i) => i.selected && i.supportsExif
          ? _propose(i, i.fileModified, DateSource.fileModified)
          : i,
    );
    _showAll();
  }

  Future<FixBatchResult?> applySelected() async {
    final queue = state;
    final items = _shown;
    final settings = ref.read(settingsProvider);
    return _job.run('Saving dates…', (token, onProgress) async {
      final result = await ref
          .read(timestampWriterProvider)
          .apply(
            items,
            operationType: queue.strategy.name,
            createBackup: settings.createBackupBeforeApply,
            writeExif: settings.writeExif,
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

  /// The ticked files, or every usable one shown when none are ticked, as is
  /// the case straight after saving.
  List<MediaItem> get copyable {
    final usable = [
      for (final i in _shown)
        if (i.isSelectable) i,
    ];
    final ticked = [
      for (final i in usable)
        if (i.selected) i,
    ];
    return ticked.isEmpty ? usable : ticked;
  }

  Future<OrderedCopyResult?> copyInOrder() {
    final root = state.root!;
    final files = [for (final i in copyable) (i.path, i.fileModified)];
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return _job.run('Copying in date order…', (token, onProgress) async {
      final result = await copyInDateOrder(
        files,
        destination: Directory(p.join(root, orderedFolderName, stamp)),
        cancelToken: token,
        onProgress: onProgress,
        index: ref.read(mediaPlatformProvider).indexFile,
      );
      for (final error in result.errors) {
        _log.add(
          LogEntry(
            timestamp: DateTime.now(),
            level: LogLevel.error,
            message: error,
          ),
        );
      }
      return result;
    });
  }

  void _markWritten(FixBatchResult result) => _map((i) {
    final modified = result.written[i.path];
    if (modified == null) return i;
    return i.copyWith(
      fileModified: modified,
      exifDateTimeOriginal:
          i.kind == MediaKind.image && result.exifWritten.contains(i.path)
          ? i.proposedDate
          : null,
      videoCreationDate:
          i.kind == MediaKind.video && result.exifWritten.contains(i.path)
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

/// True once the settings or name rules no longer match the loaded list.
final scanOutdatedProvider = Provider<bool>((ref) {
  final (key, strategy) = ref.watch(
    mediaQueueProvider.select((q) => (q.scanKey, q.strategy)),
  );
  return key != null &&
      key !=
          scanKeyFor(
            ref.watch(settingsProvider),
            ref.watch(patternsProvider),
            strategy,
          );
});

/// Files the Apply button would change.
final applicableCountProvider = Provider<int>((ref) {
  final writeExif =
      ref.watch(settingsProvider.select((s) => s.writeExif)) &&
      ref.watch(mediaPlatformProvider).canWriteExif;
  final status = ref.watch(previewQueryProvider).status;
  return ref
      .watch(mediaQueueProvider)
      .shownBy(status)
      .where((i) => i.canApply(writeExif: writeExif))
      .length;
});
