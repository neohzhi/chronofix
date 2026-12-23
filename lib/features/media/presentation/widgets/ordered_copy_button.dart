import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/core/text/plural.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/data/ordered_copy.dart';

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
      tooltip: 'Copy in date order',
      icon: const Icon(Icons.drive_file_move_outlined),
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
      title: 'Copy ${fileCount(count)} in date order?',
      message:
          'For galleries that sort by the date added. Copies use saved file '
          'dates and go into "$orderedFolderName". Originals stay, so your '
          'gallery will show both and you need the free space. Takes about '
          '$minutes min or more. Keep ChronoFix open.',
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
