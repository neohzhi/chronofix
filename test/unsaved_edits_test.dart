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

  test('an ordered copy waits for hand-set dates to be saved', () {
    bool blocks(ItemStatus status) =>
        MediaQueue.needsSaveBeforeCopy(queue(status, selected: false).items);
    expect(blocks(ItemStatus.ready), isTrue);
    expect(blocks(ItemStatus.warning), isTrue);
    // Equal to the date already on disk, so the order is right.
    expect(blocks(ItemStatus.alreadyMatched), isFalse);
  });

  test('a written manual date is not', () {
    expect(
      queue(ItemStatus.alreadyMatched, selected: false).hasUnsavedEdits,
      isFalse,
    );
  });
}
