import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/features/backups/data/backup_repository.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';

class FakeBackups implements BackupRepository {
  final rows = <int, BackupEntry>{};
  var _nextId = 0;

  @override
  Future<int> insertEntry(BackupEntry entry) async {
    rows[++_nextId] = entry;
    return _nextId;
  }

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
