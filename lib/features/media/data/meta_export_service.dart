import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Dates from a Facebook or Instagram JSON export, looked up by media path.
class MetaExportIndex {
  MetaExportIndex._(this._byName);

  final Map<String, List<(String uri, DateTime date)>> _byName;

  /// Reads every `.json` file under [root]. Unreadable ones are skipped, and
  /// an unreadable folder does not end the walk.
  static Future<MetaExportIndex> load(
    String root, {
    bool Function()? isCancelled,
  }) async {
    final byName = <String, List<(String, DateTime)>>{};

    void visit(Object? node) {
      if (node is List) {
        node.forEach(visit);
      } else if (node is Map) {
        final uri = node['uri'];
        // The capture time is nested deeper than the upload time.
        final taken = _find(node, 'taken_timestamp');
        final seconds = _isDate(taken) ? taken : node['creation_timestamp'];
        if (uri is String && _isDate(seconds)) {
          byName.putIfAbsent(p.posix.basename(uri), () => []).add((
            uri,
            DateTime.fromMillisecondsSinceEpoch((seconds as int) * 1000),
          ));
        }
        node.values.forEach(visit);
      }
    }

    final pending = <Directory>[Directory(root)];
    while (pending.isNotEmpty && !(isCancelled?.call() ?? false)) {
      try {
        await for (final entity in pending.removeLast().list(
          followLinks: false,
        )) {
          if (isCancelled?.call() ?? false) break;
          if (entity is Directory) pending.add(entity);
          if (entity is! File || p.extension(entity.path) != '.json') continue;
          try {
            // Export indexes are small; a huge file is something else.
            if (await entity.length() > 32 << 20) continue;
            visit(jsonDecode(await entity.readAsString()));
          } on FormatException {
            continue;
          } on FileSystemException {
            continue;
          }
        }
      } on FileSystemException {
        // Keep what was read; unmatched files are flagged per item.
      }
    }
    return MetaExportIndex._(byName);
  }

  /// Rejects values that are not seconds from 1970 to 2100.
  static bool _isDate(Object? value) =>
      value is int && value > 0 && value < 4102444800;

  static Object? _find(Object? node, String key) {
    if (node is Map && node[key] != null) return node[key];
    final children = node is Map
        ? node.values
        : node is List
        ? node
        : const <Object?>[];
    for (final child in children) {
      final found = _find(child, key);
      if (found != null) return found;
    }
    return null;
  }

  /// A full path match wins. A bare name counts only when it is unambiguous.
  DateTime? dateFor(String path) {
    final entries = _byName[p.basename(path)];
    if (entries == null) return null;
    final normalized = p.toUri(path).path;
    for (final (uri, date) in entries) {
      if (normalized.endsWith('/${Uri(path: uri).path}')) return date;
    }
    final dates = {for (final (_, date) in entries) date};
    return dates.length == 1 ? dates.single : null;
  }
}
