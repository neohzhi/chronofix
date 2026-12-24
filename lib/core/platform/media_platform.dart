import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final mediaPlatformProvider = Provider<MediaPlatform>(
  (ref) => const MediaPlatform(),
);

/// Native Android work: reading and writing EXIF, and re-indexing the gallery.
class MediaPlatform {
  const MediaPlatform();

  static const MethodChannel _channel = MethodChannel('chronofix/media');

  bool get canWriteExif => Platform.isAndroid;

  /// Where this user's internal storage is mounted. Android only.
  Future<String> storageRoot() async =>
      await _channel.invokeMethod<String>('storageRoot') ??
      '/storage/emulated/0';

  /// Raw EXIF date and offset tags; a missing tag has a `null` value.
  Future<Map<String, String?>> readExif(String path) async {
    final tags = await _channel.invokeMapMethod<String, String?>('readExif', {
      'path': path,
    });
    return tags ?? const {};
  }

  /// A `null` value removes the tag.
  Future<void> writeExif(String path, Map<String, String?> tags) =>
      _channel.invokeMethod<void>('writeExif', {'path': path, 'tags': tags});

  /// Adds one file to the media library and waits until it is there.
  Future<void> indexFile(String path) => _channel
      .invokeMethod<void>('indexFile', {'path': path})
      .timeout(const Duration(seconds: 15));

  Future<void> refreshGallery(List<String> paths) async {
    if (paths.isEmpty) return;
    try {
      await _channel.invokeMethod<void>('scanFiles', {'paths': paths});
    } on MissingPluginException {
      // Only implemented on Android.
    } on PlatformException {
      // Best effort: the files themselves are already updated.
    }
  }
}
