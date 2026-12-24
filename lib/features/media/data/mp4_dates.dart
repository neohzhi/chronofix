import 'dart:io';
import 'dart:typed_data';

/// The creation and modification times in an MP4 or MOV header, patched in
/// place so the file never changes size.
///
/// A snapshot is `offset:width:value` triples, which is also the backup format.
abstract final class Mp4Dates {
  static const _epochOffset = 2082844800; // 1904-01-01 to 1970-01-01
  static const _containers = {'moov', 'trak', 'mdia'};
  static const _headers = {'mvhd', 'tkhd', 'mdhd'};

  /// `null` when nothing should be written: no readable movie header, a time
  /// the header cannot hold, or [onlyMissing] and a capture time already set.
  static Future<({String before, String after})?> plan(
    File file,
    DateTime time, {
    required bool onlyMissing,
  }) async {
    final fields = await _fields(file);
    final movie = fields.where((f) => f.box == 'mvhd').firstOrNull;
    if (movie == null) return null;
    // 1990 onwards counts as a real date; cameras leave 0 or junk when unset.
    if (onlyMissing && movie.value >= _epochOffset + 631152000) return null;
    final value = time.millisecondsSinceEpoch ~/ 1000 + _epochOffset;
    if (value < 0 || fields.any((f) => f.width == 4 && value > 0xFFFFFFFF)) {
      return null;
    }
    return (
      before: [for (final f in fields) '${f.at}:${f.width}:${f.value}']
          .join(';'),
      after: [for (final f in fields) '${f.at}:${f.width}:$value'].join(';'),
    );
  }

  /// Refuses a snapshot whose positions no longer match the file, so a
  /// replaced or re-encoded video is never overwritten blindly.
  static Future<void> write(File file, String snapshot) async {
    final layout = {for (final f in await _fields(file)) '${f.at}:${f.width}'};
    final values = [
      for (final part in snapshot.split(';'))
        part.split(':').map(int.parse).toList(),
    ];
    if (values.any((v) => !layout.contains('${v[0]}:${v[1]}'))) {
      throw const FileSystemException('Video changed since it was read');
    }
    final raf = await file.open(mode: FileMode.append);
    try {
      for (final [at, width, value] in values) {
        final bytes = ByteData(width);
        width == 4 ? bytes.setUint32(0, value) : bytes.setUint64(0, value);
        await raf.setPosition(at);
        await raf.writeFrom(bytes.buffer.asUint8List());
      }
      await raf.flush();
    } finally {
      await raf.close();
    }
  }

  static Future<List<({String box, int at, int width, int value})>> _fields(
    File file,
  ) async {
    final found = <({String box, int at, int width, int value})>[];
    final raf = await file.open();
    var budget = 4096; // Bounds the walk through a corrupt file.

    Future<void> walk(int offset, int end) async {
      while (offset + 8 <= end && budget-- > 0) {
        await raf.setPosition(offset);
        final head = ByteData.sublistView(await raf.read(16));
        if (head.lengthInBytes < 8) return;
        var size = head.getUint32(0);
        var headerSize = 8;
        if (size == 1) {
          if (head.lengthInBytes < 16) return;
          size = head.getUint64(8);
          headerSize = 16;
        } else if (size == 0) {
          size = end - offset;
        }
        if (size < headerSize || size > end - offset) return;
        final type = String.fromCharCodes([
          for (var i = 4; i < 8; i++) head.getUint8(i),
        ]);
        final body = offset + headerSize;
        if (_containers.contains(type)) {
          await walk(body, offset + size);
        } else if (_headers.contains(type)) {
          await raf.setPosition(body);
          final version = await raf.readByte();
          final width = version == 0 ? 4 : 8;
          // Version and flags, then creation and modification times.
          if (version <= 1 && body + 4 + width * 2 <= offset + size) {
            await raf.setPosition(body + 4);
            final times = ByteData.sublistView(await raf.read(width * 2));
            for (var i = 0; i < 2; i++) {
              found.add((
                box: type,
                at: body + 4 + width * i,
                width: width,
                value: width == 4
                    ? times.getUint32(width * i)
                    : times.getUint64(width * i),
              ));
            }
          }
        }
        offset += size;
      }
    }

    try {
      await walk(0, await raf.length());
    } finally {
      await raf.close();
    }
    return found;
  }
}
