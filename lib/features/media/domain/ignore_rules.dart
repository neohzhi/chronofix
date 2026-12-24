import 'package:path/path.dart' as p;

/// A rule matches a whole folder name or file name (with or without its
/// extension), ignoring case. `*` is a wildcard, e.g. `*sticker*`.
///
/// [relativePath] is relative to the picked folder, so system directories such
/// as the app cache never cause a match.
bool isIgnoredPath(String relativePath, List<String> rules) {
  final segments = p.split(relativePath.toLowerCase());
  if (segments.isEmpty) return false;
  final names = [...segments, p.basenameWithoutExtension(segments.last)];
  for (final rule in rules) {
    final clean = rule.trim().toLowerCase();
    if (clean.isEmpty) continue;
    final pattern = RegExp(
      '^${clean.split('*').map(RegExp.escape).join('.*')}\$',
    );
    if (names.any(pattern.hasMatch)) return true;
  }
  return false;
}
