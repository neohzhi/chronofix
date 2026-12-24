import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/media/domain/folder_path.dart';

void main() {
  String? path(String uri) =>
      folderPathFromUri(Uri.parse(uri), primaryRoot: '/storage/emulated/0');
  const external = 'content://com.android.externalstorage.documents/tree';
  const downloads = 'content://com.android.providers.downloads.documents/tree';

  test('maps tree URIs to folders', () {
    expect(
      path('$external/primary%3ADCIM%2FCamera'),
      '/storage/emulated/0/DCIM/Camera',
    );
    expect(path('$external/1A2B-3C4D%3APhotos'), '/storage/1A2B-3C4D/Photos');
    expect(path('$external/primary%3A'), '/storage/emulated/0');
    expect(path('$downloads/downloads'), '/storage/emulated/0/Download');
  });

  test('rejects folders with no safe path', () {
    expect(path('content://com.example.cloud/tree/abc'), isNull);
    expect(path('$external/primary%3A..%2Fdata'), isNull);
    expect(path('$downloads/msd%3A12'), isNull);
  });
}
