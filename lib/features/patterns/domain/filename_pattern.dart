class FilenamePattern {
  const FilenamePattern({
    required this.id,
    required this.label,
    required this.regexSource,
    required this.example,
    this.isCustom = false,
    this.enabled = true,
    this.hasTime = true,
    this.isUtc = false,
    this.description = '',
    this.isUnixSeconds = false,
    this.isUnixMillis = false,
  });

  final String id;
  final String label;
  final String regexSource;
  final String example;
  final bool isCustom;
  final bool enabled;
  final bool hasTime;
  final bool isUtc;
  final String description;
  final bool isUnixSeconds;
  final bool isUnixMillis;

  /// WhatsApp strips photo dates, so the day in its file name is trusted.
  static const whatsAppMediaId = 'whatsapp_wa';

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'regexSource': regexSource,
    'example': example,
    'isCustom': isCustom,
    'enabled': enabled,
    'hasTime': hasTime,
    'isUtc': isUtc,
    'description': description,
    'isUnixSeconds': isUnixSeconds,
    'isUnixMillis': isUnixMillis,
  };

  factory FilenamePattern.fromJson(Map<String, dynamic> json) {
    return FilenamePattern(
      id:
          json['id'] as String? ??
          'custom_${DateTime.now().millisecondsSinceEpoch}',
      label: json['label'] as String? ?? 'Custom Pattern',
      regexSource: json['regexSource'] as String? ?? '',
      example: json['example'] as String? ?? '',
      isCustom: json['isCustom'] as bool? ?? true,
      enabled: json['enabled'] as bool? ?? true,
      hasTime: json['hasTime'] as bool? ?? true,
      isUtc: json['isUtc'] as bool? ?? false,
      description: json['description'] as String? ?? '',
      isUnixSeconds: json['isUnixSeconds'] as bool? ?? false,
      isUnixMillis: json['isUnixMillis'] as bool? ?? false,
    );
  }

  FilenamePattern copyWith({
    String? label,
    String? regexSource,
    String? example,
    bool? enabled,
    bool? hasTime,
    bool? isUtc,
    String? description,
  }) {
    return FilenamePattern(
      id: id,
      label: label ?? this.label,
      regexSource: regexSource ?? this.regexSource,
      example: example ?? this.example,
      isCustom: isCustom,
      enabled: enabled ?? this.enabled,
      hasTime: hasTime ?? this.hasTime,
      isUtc: isUtc ?? this.isUtc,
      description: description ?? this.description,
      isUnixSeconds: isUnixSeconds,
      isUnixMillis: isUnixMillis,
    );
  }

  /// Built-in high-precision patterns inspired by real-world Android/iOS/app cameras.
  /// Ordered from most-specific to least-specific to prevent false matches.
  static List<FilenamePattern> builtInDefaults() => const [
    FilenamePattern(
      id: 'iso_utc_full',
      label: 'ISO 8601 UTC',
      regexSource: r'(?<y>\d{4})-(?<m>\d{2})-(?<d>\d{2})[T_ ](?<H>\d{2})[:\-](?<M>\d{2})[:\-](?<S>\d{2})(?:\.\d+)?Z',
      example: '2024-08-15T14:30:22.123Z.jpg',
      isUtc: true,
      description: 'Full ISO 8601 timestamp ending in Z (UTC).',
    ),
    FilenamePattern(
      id: 'iso_basic',
      label: 'ISO / Screenshot (YYYY-MM-DD HH-MM-SS)',
      regexSource: r'(?<!\d)(?<y>\d{4})[-_.:\s](?<m>\d{2})[-_.:\s](?<d>\d{2})[T\-_.\s](?<H>\d{2})[-_.:\s](?<M>\d{2})[-_.:\s](?<S>\d{2})(?!\d)',
      example: 'Screenshot_2024-08-15-14-30-22.png',
      description: 'Matches dashes, dots, underscores, colons, or spaces.',
    ),
    FilenamePattern(
      id: 'compact_t',
      label: 'Compact ISO (YYYYMMDDTHHMMSS)',
      regexSource: r'(?<!\d)(?<y>\d{4})(?<m>\d{2})(?<d>\d{2})T(?<H>\d{2})(?<M>\d{2})(?<S>\d{2})(?!\d)',
      example: '20240815T143022.jpg',
      description: 'Basic ISO 8601 format with T separator.',
    ),
    // Pixel names hold UTC, so this must come before the local camera rule.
    FilenamePattern(
      id: 'pixel_utc',
      label: 'Pixel Camera (PXL_YYYYMMDD_HHMMSS, UTC)',
      regexSource: r'PXL_(?<y>\d{4})(?<m>\d{2})(?<d>\d{2})_(?<H>\d{2})(?<M>\d{2})(?<S>\d{2})(?:\d{3})?(?!\d)',
      example: 'PXL_20240815_063022123.jpg',
      isUtc: true,
      description: 'Google Pixel Camera photos and videos.',
    ),
    FilenamePattern(
      id: 'camera_std',
      label: 'Camera Standard (IMG/VID_YYYYMMDD_HHMMSS)',
      regexSource: r'(?<!\d)(?<y>\d{4})(?<m>\d{2})(?<d>\d{2})[_\-\s](?<H>\d{2})(?<M>\d{2})(?<S>\d{2})(?:\d{0,3})(?!\d)',
      example: 'IMG_20240815_143022.jpg',
      description: 'Android Camera, Samsung, OnePlus, Signal, etc.',
    ),
    FilenamePattern(
      id: 'compact_14',
      label: 'Compact 14-digit (YYYYMMDDHHMMSS)',
      regexSource: r'(?<!\d)(?<y>\d{4})(?<m>\d{2})(?<d>\d{2})(?<H>\d{2})(?<M>\d{2})(?<S>\d{2})(?!\d)',
      example: '20240815143022_01.jpg',
      description: 'Continuous 14-digit date & time stamp.',
    ),
    FilenamePattern(
      id: 'compact_dot_sec',
      label: 'Compact Dot Seconds (YYYYMMDDHHMM.SS)',
      regexSource: r'(?<!\d)(?<y>\d{4})(?<m>\d{2})(?<d>\d{2})(?<H>\d{2})(?<M>\d{2})\.(?<S>\d{2})(?!\d)',
      example: '202408151430.22.jpg',
      description: 'Date/time with dot before seconds.',
    ),
    // The lookahead stops an unknown day-period suffix being read as 24-hour.
    FilenamePattern(
      id: 'date_at_time',
      label: 'WhatsApp / macOS (YYYY-MM-DD at HH.MM.SS)',
      regexSource: r'(?<!\d)(?<y>\d{4})-(?<m>\d{2})-(?<d>\d{2}) at (?<H>\d{1,2})\.(?<M>\d{2})\.(?<S>\d{2})(?:\s?(?<ap>[AaPp])\.?[Mm]\.?)?(?=$|[._\-]| \()',
      example: 'WhatsApp Image 2024-08-15 at 2.30.22 PM.jpeg',
      description: '24-hour, or 12-hour with AM/PM.',
    ),
    FilenamePattern(
      id: 'date_hm',
      label: 'Date + Hour:Minute (YYYY-MM-DD HH-MM)',
      regexSource: r'(?<!\d)(?<y>\d{4})[-_.:\s](?<m>\d{2})[-_.:\s](?<d>\d{2})[T\-_.\s](?<H>\d{2})[-_.:\s](?<M>\d{2})(?!\d)',
      example: 'Scan_2024-08-15_14-30.jpg',
      description: 'Date with hours and minutes (seconds default to 00).',
    ),
    FilenamePattern(
      id: whatsAppMediaId,
      label: 'WhatsApp Media (IMG/VID-YYYYMMDD-WAxxxx)',
      regexSource:
          r'(?:IMG|VID|AUD|DOC|PTT)[-_](?<y>\d{4})(?<m>\d{2})(?<d>\d{2})-WA\d+',
      example: 'IMG-20230512-WA0001.jpg',
      hasTime: false,
      description: 'Explicitly ignores WA sequence digits so they are not treated as time.',
    ),
    FilenamePattern(
      id: 'date_sep_only',
      label: 'Date Only (YYYY-MM-DD)',
      regexSource:
          r'(?<!\d)(?<y>\d{4})[-_.:\s](?<m>\d{2})[-_.:\s](?<d>\d{2})(?!\d)',
      example: 'Photo_2024-08-15.jpg',
      hasTime: false,
      description: 'Matches separated date without time component.',
    ),
    FilenamePattern(
      id: 'date_compact_only',
      label: 'Compact Date Only (YYYYMMDD)',
      regexSource: r'(?<!\d)(?<y>\d{4})(?<m>\d{2})(?<d>\d{2})(?!\d)',
      example: 'SAVE_20240815_12.jpg',
      hasTime: false,
      description: '8-digit calendar date with strict month/day validation.',
    ),
    FilenamePattern(
      id: 'unix_millis',
      label: 'Unix Epoch (13-digit ms)',
      regexSource: r'(?<!\d)(?<epoch>1[0-9]{12})(?!\d)',
      example: 'FB_IMG_1723732222000.jpg',
      isUtc: true,
      isUnixMillis: true,
      description: 'Common in Facebook/Messenger/Reddit downloads.',
    ),
    FilenamePattern(
      id: 'unix_seconds',
      label: 'Unix Epoch (10-digit s)',
      regexSource: r'(?<!\d)(?<epoch>1[0-9]{9})(?!\d)',
      example: 'download_1723732222.png',
      isUtc: true,
      isUnixSeconds: true,
      description: '10-digit Unix timestamp in seconds.',
    ),
  ];
}
