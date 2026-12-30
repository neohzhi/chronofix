import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'package:chronofix/core/job/cancellation_token.dart';
import 'package:chronofix/features/media/data/google_takeout_service.dart';
import 'package:chronofix/features/media/data/meta_export_service.dart';
import 'package:chronofix/features/media/data/metadata_service.dart';
import 'package:chronofix/features/media/domain/date_status.dart';
import 'package:chronofix/features/media/domain/fix_strategy.dart';
import 'package:chronofix/features/media/domain/ignore_rules.dart';
import 'package:chronofix/features/media/domain/media_item.dart';
import 'package:chronofix/features/media/domain/ordered_folder.dart';
import 'package:chronofix/features/patterns/domain/filename_parser.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';

final mediaScannerProvider = Provider<MediaScanner>((ref) => MediaScanner());

/// Reads files and proposes timestamps. Never writes.
class MediaScanner {
  MediaScanner({
    this._metadata = const MetadataService(),
    this._filenameParser = const FilenameParserService(),
    this._takeout = const GoogleTakeoutService(),
  });

  final MetadataService _metadata;
  final FilenameParserService _filenameParser;
  final GoogleTakeoutService _takeout;

  /// [root] is the picked folder, or `null` for individually picked files.
  Future<List<MediaItem>> scanFiles(
    List<String> rawPaths, {
    required FixStrategy strategy,
    required AppSettings settings,
    required List<FilenamePattern> patterns,
    String? root,
    void Function(int done, int total)? onProgress,
    CancellationToken? cancelToken,
  }) async {
    final paths = {for (final raw in rawPaths) p.normalize(raw)}.toList();
    final items = <MediaItem>[];
    final meta = strategy == FixStrategy.metaExport && root != null
        ? await MetaExportIndex.load(
            root,
            isCancelled: () => cancelToken?.isCancelled ?? false,
          )
        : null;
    for (var i = 0; i < paths.length; i++) {
      if (cancelToken?.isCancelled == true) break;
      onProgress?.call(i + 1, paths.length);
      items.add(
        await _inspectSingle(
          paths[i],
          root: root,
          strategy: strategy,
          settings: settings,
          patterns: patterns,
          metaExport: meta,
        ),
      );
    }
    return items;
  }

  /// Walks folder by folder so one unreadable subfolder cannot end the scan.
  Future<List<String>> collectMediaPaths(
    String root, {
    CancellationToken? cancelToken,
  }) async {
    final results = <String>[];
    final pending = <Directory>[Directory(root)];
    while (pending.isNotEmpty && cancelToken?.isCancelled != true) {
      final folder = pending.removeLast();
      try {
        await for (final entity in folder.list(followLinks: false)) {
          if (entity is Directory) {
            if (p.basename(entity.path) != orderedFolderName) {
              pending.add(entity);
            }
          } else if (entity is File &&
              MediaExtensions.classify(p.extension(entity.path)) !=
                  MediaKind.unsupported) {
            results.add(entity.path);
          }
        }
      } on FileSystemException {
        // An unreadable root is a failure, not an empty folder.
        if (folder.path == root) rethrow;
      }
    }
    return results..sort();
  }

  Future<MediaItem> _inspectSingle(
    String filePath, {
    required String? root,
    required FixStrategy strategy,
    required AppSettings settings,
    required List<FilenamePattern> patterns,
    required MetaExportIndex? metaExport,
  }) async {
    final name = p.basename(filePath);
    final ext = p.extension(filePath);
    final kind = MediaExtensions.classify(ext);

    final file = File(filePath);
    final bool exists;
    try {
      exists = await file.exists();
    } catch (e) {
      return MediaItem(
        path: filePath,
        name: name,
        extension: ext,
        kind: kind,
        sizeBytes: 0,
        fileModified: DateTime.fromMillisecondsSinceEpoch(0),
        status: ItemStatus.error,
        errorMessage: 'Cannot access file: $e',
        selected: false,
      );
    }

    if (!exists) {
      return MediaItem(
        path: filePath,
        name: name,
        extension: ext,
        kind: kind,
        sizeBytes: 0,
        fileModified: DateTime.fromMillisecondsSinceEpoch(0),
        status: ItemStatus.error,
        errorMessage: 'File no longer exists.',
        selected: false,
      );
    }

    final FileStat stat;
    try {
      stat = await file.stat();
    } catch (e) {
      return MediaItem(
        path: filePath,
        name: name,
        extension: ext,
        kind: kind,
        sizeBytes: 0,
        fileModified: DateTime.fromMillisecondsSinceEpoch(0),
        status: ItemStatus.error,
        errorMessage: 'Cannot stat file: $e',
        selected: false,
      );
    }

    final relative = root == null ? name : p.relative(filePath, from: root);
    if (isIgnoredPath(relative, settings.ignorePatterns)) {
      return MediaItem(
        path: filePath,
        name: name,
        extension: ext,
        kind: kind,
        sizeBytes: stat.size,
        fileModified: stat.modified,
        status: ItemStatus.ignored,
        warnings: const ['Matched ignore list rule.'],
        selected: false,
      );
    }

    if (stat.size == 0) {
      return MediaItem(
        path: filePath,
        name: name,
        extension: ext,
        kind: kind,
        sizeBytes: 0,
        fileModified: stat.modified,
        status: ItemStatus.error,
        errorMessage: 'Zero-byte file skipped.',
        selected: false,
      );
    }

    final warnings = <String>[];
    final asUtc = settings.timezoneMode == TimezoneMode.utc;

    DateTime? exifOrig;
    DateTime? exifDig;
    DateTime? exifDt;
    DateTime? videoCreated;
    DateTime? takeoutDate;
    DateTime? filenameDate;
    String? filenameLabel;
    var filenameNeedsReview = false;

    // 1. Metadata extraction
    // Photos are always read, so an existing capture date is never overwritten.
    final usesMetadata =
        strategy == FixStrategy.metadataOnly ||
        strategy == FixStrategy.metadataThenFilename;
    if (kind == MediaKind.image) {
      final meta = await _metadata.readImageExif(file, asUtc: asUtc);
      exifOrig = meta.exifDateTimeOriginal;
      exifDig = meta.exifDateTimeDigitized;
      exifDt = meta.exifDateTime;
      if (usesMetadata) warnings.addAll(meta.warnings);
    } else if (kind == MediaKind.video) {
      final meta = await _metadata.readVideoCreationDate(file);
      videoCreated = meta.videoCreationDate;
      if (usesMetadata) warnings.addAll(meta.warnings);
    }

    // 2. Filename parsing
    if (strategy.readsNames) {
      final parsed = _filenameParser.parse(
        name,
        patterns: patterns,
        fallbackHour: settings.fallbackHour,
        fallbackMinute: settings.fallbackMinute,
        asUtc: asUtc,
      );
      if (parsed != null) {
        filenameDate = parsed.date;
        filenameLabel = parsed.patternLabel;
        filenameNeedsReview = parsed.needsReview;
        warnings.addAll(parsed.warnings);
      }
    }

    // 3. Google Takeout JSON sidecar
    if (strategy == FixStrategy.googleTakeout) {
      final match = await _takeout.findAndParseSidecar(filePath);
      if (match != null) {
        takeoutDate = match.date;
        if (match.fieldUsed == 'creationTime') {
          warnings.add('Upload time, not capture time.');
        }
        if (match.isUncertain) {
          warnings.add('Takeout match not confirmed.');
        }
      } else {
        warnings.add('No Takeout .json found.');
      }
    }

    final metaDate = metaExport?.dateFor(filePath);
    if (strategy == FixStrategy.metaExport && metaDate == null) {
      warnings.add('Not in the export.');
    }

    // 4. Resolve best proposed date by strategy priority
    DateTime? proposed;
    var source = DateSource.none;

    if (strategy == FixStrategy.metaExport) {
      if (metaDate != null) {
        proposed = metaDate;
        source = DateSource.metaExport;
      }
    } else if (strategy == FixStrategy.googleTakeout) {
      if (takeoutDate != null) {
        proposed = takeoutDate;
        source = DateSource.googleTakeout;
      }
    } else if (strategy == FixStrategy.filenameOnly) {
      if (filenameDate != null) {
        proposed = filenameDate;
        source = DateSource.filename;
      }
    } else if (usesMetadata) {
      if (exifOrig != null) {
        proposed = exifOrig;
        source = DateSource.exifOriginal;
      } else if (exifDig != null) {
        proposed = exifDig;
        source = DateSource.exifDigitized;
      } else if (exifDt != null) {
        proposed = exifDt;
        source = DateSource.exifDateTime;
      } else if (videoCreated != null) {
        proposed = videoCreated;
        source = DateSource.quickTimeCreation;
      } else if (strategy == FixStrategy.metadataThenFilename &&
          filenameDate != null) {
        proposed = filenameDate;
        source = DateSource.filename;
      }
    }

    // 5. Status & range validation
    ItemStatus status;
    var defaultSelected = true;

    if (proposed == null) {
      // In manual mode nothing is picked for the user.
      status = ItemStatus.missingSource;
      defaultSelected = false;
    } else {
      final evaluation = evaluateDate(proposed, stat.modified, settings);
      // Sidecar notes such as "upload time only" also need a human check.
      final uploadTimeOnly =
          source == DateSource.googleTakeout && warnings.isNotEmpty;
      warnings.addAll(evaluation.warnings);
      // A guess from the name only matters if it would change something.
      final unsure =
          source == DateSource.filename &&
          filenameNeedsReview &&
          evaluation.status == ItemStatus.ready;
      status = uploadTimeOnly || unsure
          ? ItemStatus.warning
          : evaluation.status;
      // Suspicious dates require an explicit opt-in.
      defaultSelected = status == ItemStatus.ready;
    }

    return MediaItem(
      path: filePath,
      name: name,
      extension: ext,
      kind: kind,
      sizeBytes: stat.size,
      fileModified: stat.modified,
      exifDateTimeOriginal: exifOrig,
      exifDateTimeDigitized: exifDig,
      exifDateTime: exifDt,
      videoCreationDate: videoCreated,
      takeoutDate: takeoutDate,
      filenameDate: filenameDate,
      filenamePatternLabel: filenameLabel,
      proposedDate: proposed,
      dateSource: source,
      status: status,
      warnings: warnings,
      selected: defaultSelected,
    );
  }
}
