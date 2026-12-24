import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

class TakeoutMatchResult {
  const TakeoutMatchResult({
    required this.date,
    required this.jsonPath,
    required this.fieldUsed,
  });

  final DateTime date;
  final String jsonPath;
  final String fieldUsed;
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

    final candidates = <String>[
      '$fileName.json',
      '$fileName.supplemental-metadata.json',
      '$fileName.suppl.json',
      '$stem.json',
    ];

    // Handle Google Takeout duplicate numbering: photo(1).jpg -> photo.jpg(1).json
    final dupMatch = _dupSuffixRx.firstMatch(stem);
    if (dupMatch != null) {
      final numPart = dupMatch.group(0)!;
      final baseStem = stem.substring(0, dupMatch.start);
      candidates.add('$baseStem$ext$numPart.json');
      candidates.add('$baseStem$ext.supplemental-metadata$numPart.json');
    }

    // Handle -edited variants: photo-edited.jpg -> photo.jpg.json
    if (_editedSuffixRx.hasMatch(stem)) {
      final baseStem = stem.replaceFirst(_editedSuffixRx, '');
      candidates.add('$baseStem$ext.json');
      candidates.add('$baseStem$ext.supplemental-metadata.json');
    }

    // Add the truncated form of every long candidate, including
    // `.supplemental-metadata` cut part-way through.
    candidates.addAll([
      for (final name in candidates)
        if (name.length - '.json'.length > _maxSidecarStem)
          '${name.substring(0, _maxSidecarStem)}.json',
    ]);

    for (final candidateName in candidates) {
      final candidateFile = File(p.join(dir, candidateName));
      if (!await candidateFile.exists()) continue;

      final parsed = await _parseJsonFile(candidateFile);
      if (parsed != null) return parsed;
    }
    return null;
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
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
