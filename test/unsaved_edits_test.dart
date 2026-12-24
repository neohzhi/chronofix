import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/domain/media_item.dart';

void main() {
  MediaQueue queue(ItemStatus status, {required bool selected}) => MediaQueue(
    items: [
      MediaItem(
        path: 'a.jpg',
        name: 'a.jpg',
        extension: '.jpg',
        kind: MediaKind.image,
        sizeBytes: 1,
        fileModified: DateTime(2024),
        dateSource: DateSource.manual,
        status: status,
        selected: selected,
      ),
    ],
  );

  test('a staged manual date is unsaved', () {
    expect(queue(ItemStatus.ready, selected: true).hasUnsavedEdits, isTrue);
  });

  test('a written manual date is not', () {
    expect(
      queue(ItemStatus.alreadyMatched, selected: false).hasUnsavedEdits,
      isFalse,
    );
  });
}
