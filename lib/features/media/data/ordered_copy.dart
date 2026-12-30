import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:chronofix/core/job/cancellation_token.dart';

typedef OrderedCopyResult = ({int copied, List<String> errors, bool cancelled});

/// Copies files oldest first, so galleries that sort by the time a file was
/// added show them in date order. Originals are only read, never changed.
Future<OrderedCopyResult> copyInDateOrder(
  List<(String path, DateTime date)> files, {
  required Directory destination,
  required CancellationToken cancelToken,
  required Future<void> Function(String path) index,
  void Function(int done, int total)? onProgress,
  Duration gap = const Duration(milliseconds: 1100),
}) async {
  // List.sort is not stable, so equal dates need their own order.
  final ordered = [...files]
    ..sort((a, b) {
      final byDate = a.$2.compareTo(b.$2);
      if (byDate != 0) return byDate;
      final byName = _nameKey(a.$1).compareTo(_nameKey(b.$1));
      return byName != 0 ? byName : a.$1.compareTo(b.$1);
    });
  final errors = <String>[];
  var copied = 0;
  await destination.create(recursive: true);

  for (var i = 0; i < ordered.length && !cancelToken.isCancelled; i++) {
    final (path, date) = ordered[i];
    onProgress?.call(i + 1, ordered.length);
    // Galleries record the added time in whole seconds.
    final spacing = Future<void>.delayed(gap);
    final part = File(p.join(destination.path, '.chronofix-part'));
    try {
      final target = await _freeName(destination, p.basename(path));
      await File(path).copy(part.path);
      if (!await _sameBytes(File(path), part)) {
        throw const FileSystemException('Copy does not match the original');
      }
      await part.setLastModified(date);
      await part.rename(target);
      copied++;
      try {
        await index(target);
      } catch (e) {
        errors.add('${p.basename(path)}: copied, but not added to gallery: $e');
      }
    } on FileSystemException catch (e) {
      errors.add('${p.basename(path)}: ${e.message}');
      if (await part.exists()) await part.delete();
      // No space left: every later file would fail too.
      if (e.osError?.errorCode == 28) break;
    }
    if (i < ordered.length - 1) await spacing;
  }
  return (copied: copied, errors: errors, cancelled: cancelToken.isCancelled);
}

/// Pads digit runs, so `img2` sorts before `img10`.
String _nameKey(String path) => p
    .basename(path)
    .toLowerCase()
    .replaceAllMapped(RegExp(r'\d+'), (m) => m[0]!.padLeft(20, '0'));

/// Never overwrites: two folders can hold files with the same name.
Future<String> _freeName(Directory folder, String name) async {
  var path = p.join(folder.path, name);
  for (var n = 2; await File(path).exists(); n++) {
    path = p.join(
      folder.path,
      '${p.basenameWithoutExtension(name)} ($n)${p.extension(name)}',
    );
  }
  return path;
}

Future<bool> _sameBytes(File a, File b) async {
  if (await a.length() != await b.length()) return false;
  final left = await a.open();
  final right = await b.open();
  try {
    while (true) {
      final x = await left.read(1 << 16);
      final y = await right.read(1 << 16);
      if (x.length != y.length) return false;
      if (x.isEmpty) return true;
      for (var i = 0; i < x.length; i++) {
        if (x[i] != y[i]) return false;
      }
    }
  } finally {
    await left.close();
    await right.close();
  }
}
