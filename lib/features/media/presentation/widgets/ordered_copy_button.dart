import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/core/text/plural.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';

/// Android only: it relies on the media library's added time.
class OrderedCopyButton extends ConsumerWidget {
  const OrderedCopyButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(mediaQueueProvider.select((q) => q.root != null));
    if (!loaded || !ref.watch(mediaPlatformProvider).canWriteExif) {
      return const SizedBox.shrink();
    }
    return IconButton(
      tooltip: 'Fix gallery order',
      icon: const Icon(Icons.sort_rounded),
      onPressed: () => _copy(context, ref),
    );
  }

  Future<void> _copy(BuildContext context, WidgetRef ref) async {
    final queue = ref.read(mediaQueueProvider.notifier);
    final count = queue.copyable.length;
    if (count == 0) {
      showMessage(context, 'Select the files to copy first.');
      return;
    }
    final minutes = (count * 1.1 / 60).ceil();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Fix gallery order?',
      message: [
        'Makes ordered copies of ${fileCount(count)}. Originals are kept.',
        // Only long batches need a warning; each file takes about a second.
        if (count > 60) 'About $minutes min. Keep the app open.',
      ].join(' '),
      confirmLabel: 'Copy',
    );
    if (!confirmed || !context.mounted) return;
    try {
      final result = await queue.copyInOrder();
      if (result == null || !context.mounted) return;
      showMessage(
        context,
        [
          if (result.cancelled) 'Cancelled.',
          '${fileCount(result.copied)} copied.',
          if (result.errors.isNotEmpty)
            '${result.errors.length} with problems. '
                'See the activity log in History.',
        ].join(' '),
      );
    } catch (e) {
      if (context.mounted) showMessage(context, 'Could not copy: $e');
    }
  }
}
