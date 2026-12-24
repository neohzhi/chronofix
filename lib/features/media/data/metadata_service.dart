import 'dart:io';
import 'dart:typed_data';

import 'package:exif/exif.dart';
import 'package:chronofix/features/media/domain/exif_tags.dart';
import 'package:chronofix/core/date/date_validator.dart';

class ExtractedMetadata {
  const ExtractedMetadata({
    this.exifDateTimeOriginal,
    this.exifDateTimeDigitized,
    this.exifDateTime,
    this.videoCreationDate,
    this.warnings = const [],
  });

  final DateTime? exifDateTimeOriginal;
  final DateTime? exifDateTimeDigitized;
  final DateTime? exifDateTime;
  final DateTime? videoCreationDate;
  final List<String> warnings;

  DateTime? get bestImageDate =>
      exifDateTimeOriginal ?? exifDateTimeDigitized ?? exifDateTime;
}

/// Safe, bounds-checked image EXIF and ISO BMFF (MP4/MOV/M4V) metadata reader.
class MetadataService {
  const MetadataService();

  /// Difference in seconds between QuickTime epoch (1904-01-01) and Unix epoch (1970-01-01).
  static const int _quickTimeToUnixEpochSeconds = 2082844800;

  /// Max bytes read for EXIF parsing on large RAW/image files (prevents OOM).
  static const int _maxExifReadBytes = 2 * 1024 * 1024;

  /// Upper bound for the whole-file retry when the header holds no EXIF.
  static const int _maxFullReadBytes = 32 * 1024 * 1024;

  Future<ExtractedMetadata> readImageExif(
    File file, {
    bool asUtc = false,
  }) async {
    try {
      final length = await file.length();
      if (length == 0) {
        return const ExtractedMetadata(warnings: ['File is empty (0 bytes).']);
      }

      // Only read up to 2 MB to safely inspect headers without OOM on huge RAWs.
      final toRead = length < _maxExifReadBytes ? length : _maxExifReadBytes;
      final raf = await file.open(mode: FileMode.read);
      final Uint8List bytes;
      try {
        bytes = await raf.read(toRead);
      } finally {
        await raf.close();
      }

      var tags = await readExifFromBytes(bytes);
      // Some HEIC/RAW files keep EXIF after the image data.
      if (tags.isEmpty && length > toRead && length <= _maxFullReadBytes) {
        tags = await readExifFromBytes(await file.readAsBytes());
      }
      if (tags.isEmpty) {
        return const ExtractedMetadata();
      }

      final original = applyExifOffset(
        DateValidator.parseExifDate(
          tags['EXIF DateTimeOriginal']?.printable,
          asUtc: asUtc,
        ),
        tags['EXIF OffsetTimeOriginal']?.printable,
      );
      final digitized = applyExifOffset(
        DateValidator.parseExifDate(
          tags['EXIF DateTimeDigitized']?.printable,
          asUtc: asUtc,
        ),
        tags['EXIF OffsetTimeDigitized']?.printable,
      );
      final dateTime = applyExifOffset(
        DateValidator.parseExifDate(
          tags['Image DateTime']?.printable,
          asUtc: asUtc,
        ),
        tags['EXIF OffsetTime']?.printable,
      );

      final warnings = <String>[];
      if (original == null &&
          tags['EXIF DateTimeOriginal'] != null &&
          (tags['EXIF DateTimeOriginal']?.printable ?? '').trim().isNotEmpty) {
        warnings.add('Photo date is unreadable.');
      }

      return ExtractedMetadata(
        exifDateTimeOriginal: original?.toLocal(),
        exifDateTimeDigitized: digitized?.toLocal(),
        exifDateTime: dateTime?.toLocal(),
        warnings: warnings,
      );
    } catch (e) {
      return ExtractedMetadata(warnings: ['Could not read EXIF metadata: $e']);
    }
  }

  /// Streaming ISO BMFF (`moov` -> `mvhd`) creation-time reader for MP4/MOV/M4V/3GP.
  /// Never loads the whole video into memory and guards against corrupt box sizes.
  Future<ExtractedMetadata> readVideoCreationDate(File file) async {
    RandomAccessFile? raf;
    try {
      final fileSize = await file.length();
      if (fileSize < 16) {
        return const ExtractedMetadata(
          warnings: ['Video is too small to read.'],
        );
      }

      raf = await file.open(mode: FileMode.read);
      final creation = await _scanBoxesForMvhd(
        raf,
        start: 0,
        end: fileSize,
        depth: 0,
      );

      if (creation == null) {
        return const ExtractedMetadata();
      }

      final unixSeconds = creation - _quickTimeToUnixEpochSeconds;
      // Guard against unset QuickTime 0 timestamp or wild corruption
      if (unixSeconds <= 0) {
        return const ExtractedMetadata(warnings: ['Video has no date.']);
      }

      // Reasonable range: 1990-01-01 .. 2100-01-01
      if (unixSeconds < 631152000 || unixSeconds > 4102444800) {
        return const ExtractedMetadata(
          warnings: ['Video date is out of range.'],
        );
      }

      final utc = DateTime.fromMillisecondsSinceEpoch(
        unixSeconds * 1000,
        isUtc: true,
      );
      return ExtractedMetadata(videoCreationDate: utc.toLocal());
    } catch (e) {
      return ExtractedMetadata(warnings: ['Could not parse video header: $e']);
    } finally {
      await raf?.close();
    }
  }

  Future<int?> _scanBoxesForMvhd(
    RandomAccessFile raf, {
    required int start,
    required int end,
    required int depth,
  }) async {
    if (depth > 4) return null; // Prevent pathological nesting
    var offset = start;
    var guard = 0;

    while (offset + 8 <= end && guard < 2048) {
      guard++;
      await raf.setPosition(offset);
      final header = await raf.read(8);
      if (header.length < 8) return null;

      final bd = ByteData.sublistView(header);
      var boxSize = bd.getUint32(0, Endian.big);
      final boxType = String.fromCharCodes(header.sublist(4, 8));
      var headerSize = 8;

      if (boxSize == 1) {
        // 64-bit largesize
        if (offset + 16 > end) return null;
        final ext = await raf.read(8);
        if (ext.length < 8) return null;
        boxSize = ByteData.sublistView(ext).getUint64(0, Endian.big);
        headerSize = 16;
      } else if (boxSize == 0) {
        // Box extends to EOF
        boxSize = end - offset;
      }

      // Guard against corrupt/infinite loops
      if (boxSize < headerSize || offset + boxSize > end) {
        return null;
      }

      final payloadStart = offset + headerSize;
      final boxEnd = offset + boxSize;

      if (boxType == 'moov') {
        final found = await _scanBoxesForMvhd(
          raf,
          start: payloadStart,
          end: boxEnd,
          depth: depth + 1,
        );
        if (found != null) return found;
      } else if (boxType == 'mvhd') {
        if (payloadStart + 12 > boxEnd) return null;
        await raf.setPosition(payloadStart);
        final versionBytes = await raf.read(1);
        if (versionBytes.isEmpty) return null;
        final version = versionBytes[0];

        if (version == 0) {
          // 1 byte version + 3 bytes flags + 4 bytes creation_time
          await raf.setPosition(payloadStart + 4);
          final ct = await raf.read(4);
          if (ct.length < 4) return null;
          return ByteData.sublistView(ct).getUint32(0, Endian.big);
        } else if (version == 1) {
          // 1 byte version + 3 bytes flags + 8 bytes creation_time
          if (payloadStart + 12 > boxEnd) return null;
          await raf.setPosition(payloadStart + 4);
          final ct = await raf.read(8);
          if (ct.length < 8) return null;
          return ByteData.sublistView(ct).getUint64(0, Endian.big);
        }
        return null;
      }

      offset = boxEnd;
    }
    return null;
  }
}
