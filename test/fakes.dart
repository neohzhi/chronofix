import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/features/backups/data/backup_repository.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';

class FakeBackups implements BackupRepository {
  final rows = <int, BackupEntry>{};
  var _nextId = 0;

  void _set(int id, Map<String, Object?> values) =>
      rows[id] = BackupEntry.fromMap({...rows[id]!.toMap(), ...values});

  @override
  Future<int> insertEntry(BackupEntry entry) async {
    final id = ++_nextId;
    rows[id] = BackupEntry.fromMap({...entry.toMap(), 'id': id});
    return id;
  }

  @override
  Future<void> setSavedSize(int id, int size) async =>
      _set(id, {'savedSize': size});

  @override
  Future<void> markRestored(int id) async => _set(id, {'restored': 1});

  @override
  Future<BackupEntry?> previousPending(
    String filePath, {
    required int beforeId,
  }) async => [
    for (final e in rows.values.toList().reversed)
      if (e.filePath == filePath && e.id! < beforeId && !e.restored) e,
  ].firstOrNull;

  @override
  Future<void> deleteEntry(int id) async => rows.remove(id);

  @override
  Future<List<BackupEntry>> entriesForSession(String sessionId) async => [
    ...rows.values.where((e) => e.sessionId == sessionId),
  ];

  @override
  Future<List<BackupSessionSummary>> listSessions() async => [];

  @override
  Future<void> deleteSession(String sessionId) async =>
      rows.removeWhere((_, e) => e.sessionId == sessionId);
}

class FakePlatform implements MediaPlatform {
  @override
  Future<String> storageRoot() async => '/storage/emulated/0';

  final tags = <String, Map<String, String?>>{};
  var failWrites = false;

  @override
  bool get canWriteExif => true;

  @override
  Future<Map<String, String?>> readExif(String path) async => {...?tags[path]};

  @override
  Future<void> writeExif(String path, Map<String, String?> values) async {
    if (failWrites) throw Exception('disk full');
    (tags[path] ??= {}).addAll(values);
  }

  @override
  Future<void> indexFile(String path) async {}

  @override
  Future<void> refreshGallery(List<String> paths) async {}
}
