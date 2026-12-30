import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

class TakeoutMatchResult {
  const TakeoutMatchResult({
    required this.date,
    required this.jsonPath,
    required this.fieldUsed,
    this.title,
    this.isUncertain = false,
  });

  final DateTime date;
  final String jsonPath;
  final String fieldUsed;

  /// The original file name recorded in the sidecar.
  final String? title;

  /// A shortened sidecar name matched, but its [title] names another file.
  final bool isUncertain;

  TakeoutMatchResult asUncertain() => TakeoutMatchResult(
    date: date,
    jsonPath: jsonPath,
    fieldUsed: fieldUsed,
    title: title,
    isUncertain: true,
  );
}

/// Matches Google Takeout JSON sidecar metadata files against media files.
/// Handles common Takeout quirks:
/// - `<filename>.<ext>.json`
/// - `<filename>.<ext>.supplemental-metadata.json` (and truncated variants)
/// - `<filename>(1).<ext>` <-> `<filename>.<ext>(1).json`
/// - `<filename>-edited.<ext>` falling back to `<filename>.<ext>.json`
class GoogleTakeoutService {
  const GoogleTakeoutService();

  static final RegExp _dupSuffixRx = RegExp(r'\((\d+)\)$');
  static final RegExp _editedSuffixRx = RegExp(
    r'-edited$',
    caseSensitive: false,
  );

  /// Takeout cuts long sidecar names down to 46 characters plus `.json`.
  static const int _maxSidecarStem = 46;

  Future<TakeoutMatchResult?> findAndParseSidecar(String mediaPath) async {
    final dir = p.dirname(mediaPath);
    final fileName = p.basename(mediaPath);
    final ext = p.extension(fileName);
    final stem = p.basenameWithoutExtension(fileName);

    // Full sidecar names belong to this file and nothing else.
    final exact = <String>[
      '$fileName.json',
      '$fileName.supplemental-metadata.json',
      '$fileName.suppl.json',
      '$stem.json',
    ];

    // Handle -edited variants: photo-edited.jpg -> photo.jpg.json
    var baseStem = stem;
    if (_editedSuffixRx.hasMatch(stem)) {
      baseStem = stem.replaceFirst(_editedSuffixRx, '');
      exact.add('$baseStem$ext.json');
      exact.add('$baseStem$ext.supplemental-metadata.json');
    }
    final shortenable = [...exact];

    // Handle Google Takeout duplicate numbering: photo(1).jpg -> photo.jpg(1).json
    var number = '';
    final dupMatch = _dupSuffixRx.firstMatch(stem);
    if (dupMatch != null) {
      number = dupMatch.group(0)!;
      baseStem = stem.substring(0, dupMatch.start);
      exact.add('$baseStem$ext$number.json');
      exact.add('$baseStem$ext.supplemental-metadata$number.json');
    }

    for (final name in exact) {
      final parsed = await _read(dir, name);
      if (parsed != null) return parsed;
    }

    TakeoutMatchResult? doubtful;

    // Shortened names can be shared, so the title decides. A duplicate keeps
    // its number after the cut: `<46 characters>(1).json`.
    final cuts = <String>{
      for (final name
          in number.isEmpty
              ? shortenable
              : [
                  '$baseStem$ext.json',
                  '$baseStem$ext.supplemental-metadata.json',
                ])
        ?_cut(name),
    };
    for (final cut in cuts) {
      final parsed = await _read(dir, '$cut$number.json');
      if (parsed == null) continue;
      final title = parsed.title;
      if (title == null || _isTitleOf(title, baseStem, ext)) return parsed;
      doubtful ??= parsed.asUncertain();

      // Another file with the same prefix may hold the numbered sidecar.
      for (var n = 1; number.isEmpty && n <= 50; n++) {
        final other = await _read(dir, '$cut($n).json');
        if (other == null) break;
        final otherTitle = other.title;
        if (otherTitle != null && _isTitleOf(otherTitle, baseStem, ext)) {
          return other;
        }
      }
    }

    // An original whose real name ends in "(1)" loses it in the cut.
    if (number.isNotEmpty) {
      for (final name in shortenable) {
        final cut = _cut(name);
        if (cut == null) continue;
        final parsed = await _read(dir, '$cut.json');
        if (parsed?.title?.toLowerCase() == fileName.toLowerCase()) {
          return parsed;
        }
      }
    }
    return doubtful;
  }

  /// [name] as Takeout shortens it, without `.json`; `null` if short enough.
  static String? _cut(String name) =>
      name.length - '.json'.length > _maxSidecarStem
      ? name.substring(0, _maxSidecarStem)
      : null;

  /// Takeout writes `&` and `?` as `_`, and also shortens long media names, so
  /// a long name only has to begin the title.
  static bool _isTitleOf(String title, String stem, String ext) {
    final name = title.replaceAll(RegExp('[&?]'), '_').toLowerCase();
    final wanted = stem.replaceAll(RegExp('[&?]'), '_').toLowerCase();
    final found = p.basenameWithoutExtension(name);
    return p.extension(name) == ext.toLowerCase() &&
        (found == wanted ||
            (wanted.length >= _maxSidecarStem && found.startsWith(wanted)));
  }

  Future<TakeoutMatchResult?> _read(String dir, String name) async {
    final file = File(p.join(dir, name));
    return await file.exists() ? _parseJsonFile(file) : null;
  }

  Future<TakeoutMatchResult?> _parseJsonFile(File jsonFile) async {
    try {
      final raw = await jsonFile.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;

      for (final field in const ['photoTakenTime', 'creationTime']) {
        final section = decoded[field];
        if (section is! Map<String, dynamic>) continue;
        final tsRaw = section['timestamp'];
        final ts = tsRaw is int ? tsRaw : int.tryParse(tsRaw?.toString() ?? '');
        if (ts == null || ts <= 0) continue;

        // Guard reasonable Unix range: 1990-01-01 .. 2100-01-01
        if (ts < 631152000 || ts > 4102444800) continue;

        final utc = DateTime.fromMillisecondsSinceEpoch(ts * 1000, isUtc: true);
        return TakeoutMatchResult(
          date: utc.toLocal(),
          jsonPath: jsonFile.path,
          fieldUsed: field,
          title: switch (decoded['title']) {
            final String title => title,
            _ => null,
          },
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
