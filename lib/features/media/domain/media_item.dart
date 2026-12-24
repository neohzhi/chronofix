import 'package:chronofix/features/media/domain/exif_tags.dart';

enum MediaKind { image, video, unsupported }

enum DateSource {
  none,
  exifOriginal,
  exifDigitized,
  exifDateTime,
  quickTimeCreation,
  filename,
  googleTakeout,
  metaExport,
  manual,
  batchShift,
  fileModified,
}

extension DateSourceLabel on DateSource {
  String get label => switch (this) {
    DateSource.none => 'None',
    DateSource.exifOriginal => 'EXIF Original',
    DateSource.exifDigitized => 'EXIF Digitized',
    DateSource.exifDateTime => 'EXIF DateTime',
    DateSource.quickTimeCreation => 'Video Header',
    DateSource.filename => 'Filename',
    DateSource.googleTakeout => 'Takeout JSON',
    DateSource.metaExport => 'Meta export',
    DateSource.manual => 'Manual',
    DateSource.batchShift => 'Shifted',
    DateSource.fileModified => 'File date',
  };
}

enum ItemStatus {
  /// Has a valid proposed date different from current file modified date.
  ready,

  /// Current modified date already matches proposed date (within tolerance).
  alreadyMatched,

  /// No reliable date source was found.
  missingSource,

  /// Suspicious or partial issue (e.g., future date, pre-1990 epoch, corrupt header).
  warning,

  /// Excluded by user ignore list.
  ignored,

  /// Zero-byte or unreadable file.
  error,
}

class MediaItem {
  const MediaItem({
    required this.path,
    required this.name,
    required this.extension,
    required this.kind,
    required this.sizeBytes,
    required this.fileModified,
    this.exifDateTimeOriginal,
    this.exifDateTimeDigitized,
    this.exifDateTime,
    this.videoCreationDate,
    this.takeoutDate,
    this.filenameDate,
    this.filenamePatternLabel,
    this.proposedDate,
    this.dateSource = DateSource.none,
    this.status = ItemStatus.missingSource,
    this.warnings = const [],
    this.errorMessage,
    this.selected = true,
  });

  final String path;
  final String name;
  final String extension;
  final MediaKind kind;
  final int sizeBytes;
  final DateTime fileModified;

  // Discovered metadata timestamps
  final DateTime? exifDateTimeOriginal;
  final DateTime? exifDateTimeDigitized;
  final DateTime? exifDateTime;
  final DateTime? videoCreationDate;
  final DateTime? takeoutDate;
  final DateTime? filenameDate;
  final String? filenamePatternLabel;

  // Computed fix target
  final DateTime? proposedDate;
  final DateSource dateSource;
  final ItemStatus status;
  final List<String> warnings;
  final String? errorMessage;
  final bool selected;

  /// Whether the user may tick this item. Items without a date stay selectable
  /// so that a manual date can be assigned to them.
  bool get isSelectable =>
      status != ItemStatus.ignored && status != ItemStatus.error;

  bool get supportsExif =>
      kind == MediaKind.image &&
      exifWritableExtensions.contains(extension.toLowerCase());

  /// The user chose this date, so it may replace a date inside the photo.
  bool get isManualEdit =>
      dateSource == DateSource.manual ||
      dateSource == DateSource.batchShift ||
      dateSource == DateSource.fileModified;

  bool get supportsVideoDate =>
      kind == MediaKind.video &&
      const {
        '.mp4',
        '.mov',
        '.m4v',
        '.3gp',
        '.3gpp',
      }.contains(extension.toLowerCase());

  /// Automatic fixes only fill a missing capture date.
  bool get needsExif {
    final proposed = proposedDate;
    if (proposed == null || !(supportsExif || supportsVideoDate)) return false;
    final current = kind == MediaKind.video
        ? videoCreationDate
        : exifDateTimeOriginal;
    if (current == null) return true;
    return isManualEdit && current.difference(proposed).inSeconds.abs() > 2;
  }

  bool canApply({required bool writeExif}) =>
      selected &&
      proposedDate != null &&
      isSelectable &&
      (status != ItemStatus.alreadyMatched || (writeExif && needsExif));

  Duration? get delta => proposedDate?.difference(fileModified);

  MediaItem copyWith({
    DateTime? fileModified,
    DateTime? exifDateTimeOriginal,
    DateTime? exifDateTimeDigitized,
    DateTime? exifDateTime,
    DateTime? videoCreationDate,
    DateTime? takeoutDate,
    DateTime? filenameDate,
    String? filenamePatternLabel,
    DateTime? proposedDate,
    bool clearProposedDate = false,
    DateSource? dateSource,
    ItemStatus? status,
    List<String>? warnings,
    String? errorMessage,
    bool clearError = false,
    bool? selected,
  }) {
    return MediaItem(
      path: path,
      name: name,
      extension: extension,
      kind: kind,
      sizeBytes: sizeBytes,
      fileModified: fileModified ?? this.fileModified,
      exifDateTimeOriginal: exifDateTimeOriginal ?? this.exifDateTimeOriginal,
      exifDateTimeDigitized:
          exifDateTimeDigitized ?? this.exifDateTimeDigitized,
      exifDateTime: exifDateTime ?? this.exifDateTime,
      videoCreationDate: videoCreationDate ?? this.videoCreationDate,
      takeoutDate: takeoutDate ?? this.takeoutDate,
      filenameDate: filenameDate ?? this.filenameDate,
      filenamePatternLabel: filenamePatternLabel ?? this.filenamePatternLabel,
      proposedDate: clearProposedDate
          ? null
          : (proposedDate ?? this.proposedDate),
      dateSource: dateSource ?? this.dateSource,
      status: status ?? this.status,
      warnings: warnings ?? this.warnings,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selected: selected ?? this.selected,
    );
  }
}

class MediaExtensions {
  static const Set<String> images = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.gif',
    '.bmp',
    '.tif',
    '.tiff',
    '.heic',
    '.heif',
    '.avif',
    '.dng',
    '.cr2',
    '.cr3',
    '.nef',
    '.arw',
    '.orf',
    '.rw2',
    '.pef',
    '.srw',
  };

  static const Set<String> videos = {
    '.mp4',
    '.mov',
    '.m4v',
    '.mkv',
    '.avi',
    '.3gp',
    '.3gpp',
    '.webm',
    '.wmv',
    '.flv',
    '.mpg',
    '.mpeg',
  };

  static MediaKind classify(String ext) {
    final normalized = ext.toLowerCase();
    if (images.contains(normalized)) return MediaKind.image;
    if (videos.contains(normalized)) return MediaKind.video;
    return MediaKind.unsupported;
  }
}
