import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum StorageAccess { granted, needsAllFilesAccess, denied }

final storageAccessProvider = Provider<StorageAccessService>(
  (ref) => const StorageAccessService(),
);

/// Changing the modified time of a shared-storage file needs "All files access"
/// on Android 11+, and the storage permission on Android 10 and older.
class StorageAccessService {
  const StorageAccessService();

  Future<StorageAccess> check() async {
    if (!Platform.isAndroid) return StorageAccess.granted;
    final allFiles = await Permission.manageExternalStorage.status;
    if (allFiles.isGranted) return StorageAccess.granted;
    // `restricted` means this Android version predates All files access.
    if (!allFiles.isRestricted) return StorageAccess.needsAllFilesAccess;
    final legacy = await Permission.storage.request();
    return legacy.isGranted ? StorageAccess.granted : StorageAccess.denied;
  }

  Future<bool> requestAllFilesAccess() async =>
      (await Permission.manageExternalStorage.request()).isGranted;
}
