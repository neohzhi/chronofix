/// The file system path behind a picked folder.
///
/// Changing a file's modified time needs a real path, which the Storage Access
/// Framework does not offer, so Android tree URIs are mapped back to one.
/// Returns `null` for providers with no folder on disk, such as cloud drives.
String? folderPathFromUri(Uri uri, {required String primaryRoot}) {
  if (uri.isScheme('file')) return uri.toFilePath();
  final segments = uri.pathSegments;
  if (segments.length < 2 || segments.first != 'tree') return null;
  final id = segments[1];

  if (uri.host == 'com.android.providers.downloads.documents') {
    if (id == 'downloads') return '$primaryRoot/Download';
    return id.startsWith('raw:/') ? id.substring(4) : null;
  }
  if (uri.host != 'com.android.externalstorage.documents') return null;

  final colon = id.indexOf(':');
  if (colon < 0) return null;
  final volume = id.substring(0, colon);
  final folder = id.substring(colon + 1);
  if (folder.split('/').contains('..')) return null;
  final root = switch (volume) {
    'primary' => primaryRoot,
    'home' => '$primaryRoot/Documents',
    _ => '/storage/$volume',
  };
  return folder.isEmpty ? root : '$root/$folder';
}
