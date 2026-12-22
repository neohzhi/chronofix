import 'package:chronofix/core/date/date_validator.dart';

/// Formats that Android can rewrite EXIF for.
const Set<String> exifWritableExtensions = {'.jpg', '.jpeg', '.png', '.webp'};

const List<String> _dateTags = [
  'DateTime',
  'DateTimeOriginal',
  'DateTimeDigitized',
];
const List<String> _offsetTags = [
  'OffsetTime',
  'OffsetTimeOriginal',
  'OffsetTimeDigitized',
];

/// The tags to write so the photo records [date].
///
/// With [onlyMissing], dates already in [existing] are left untouched.
Map<String, String?> exifTagsFor(
  DateTime date, {
  required Map<String, String?> existing,
  required bool onlyMissing,
  required bool asUtc,
}) {
  final wall = asUtc ? date.toUtc() : date.toLocal();
  final offset = wall.timeZoneOffset;
  final minutes = offset.inMinutes.abs();
  String two(int v) => v.toString().padLeft(2, '0');
  final zone =
      '${offset.isNegative ? '-' : '+'}${two(minutes ~/ 60)}:${two(minutes % 60)}';

  final tags = <String, String?>{};
  for (var i = 0; i < _dateTags.length; i++) {
    // Blank or zeroed values count as missing.
    final hasDate = DateValidator.parseExifDate(existing[_dateTags[i]]) != null;
    if (onlyMissing && hasDate) continue;
    tags[_dateTags[i]] = DateValidator.formatExif(wall);
    tags[_offsetTags[i]] = zone;
  }
  return tags;
}
