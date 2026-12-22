import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/domain/media_item.dart';

enum PreviewFilter {
  all('All', null),
  ready('Ready', ItemStatus.ready),
  warning('Check', ItemStatus.warning),
  missing('No new date', ItemStatus.missingSource),
  matched('OK', ItemStatus.alreadyMatched);

  const PreviewFilter(this.label, this.status);

  final String label;
  final ItemStatus? status;
}

/// Lives outside the screen so it survives tab switches.
final previewQueryProvider =
    NotifierProvider<PreviewFilterController, PreviewFilter>(
      PreviewFilterController.new,
    );

class PreviewFilterController extends Notifier<PreviewFilter> {
  @override
  PreviewFilter build() => PreviewFilter.all;

  void set(PreviewFilter filter) => state = filter;
}

final visibleItemsProvider = Provider<List<MediaItem>>((ref) {
  final items = ref.watch(mediaQueueProvider).items;
  final status = ref.watch(previewQueryProvider).status;
  if (status == null) return items;
  return [
    for (final item in items)
      if (item.status == status) item,
  ];
});
