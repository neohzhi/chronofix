import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/core/text/plural.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/domain/ordered_folder.dart';

/// Explains the copies, asks first, then makes them.
Future<void> confirmAndCopyInOrder(BuildContext context, WidgetRef ref) async {
  final queue = ref.read(mediaQueueProvider.notifier);
  final files = queue.copyable;
  final count = files.length;
  if (count == 0) {
    showMessage(context, 'No files to copy.');
    return;
  }
  if (MediaQueue.needsSaveBeforeCopy(files)) {
    await showNotice(
      context,
      title: 'Save your changes first',
      message: 'Copies are ordered by saved dates.',
    );
    return;
  }
  final minutes = (count * 1.1 / 60).ceil();
  final confirmed = await showConfirmDialog(
    context,
    title: 'Photos in the wrong order?',
    message: [
      'Some apps ignore the photo date. A second copy of '
          '${fileCount(count)}, added oldest first, can line them up.',
      'Originals stay. You will see each one twice.',
      if (count > 60) 'About $minutes min. Keep the app open.',
    ].join('\n\n'),
    confirmLabel: 'Make copies',
  );
  if (!confirmed || !context.mounted) return;
  try {
    final result = await queue.copyInOrder();
    if (result == null || !context.mounted) return;
    showMessage(
      context,
      [
        if (result.cancelled) 'Cancelled.',
        '${fileCount(result.copied)} copied to "$orderedFolderName".',
        if (result.errors.isNotEmpty)
          '${result.errors.length} with problems. '
              'See the activity log in History.',
      ].join(' '),
    );
  } catch (e) {
    if (context.mounted) showMessage(context, 'Could not copy: $e');
  }
}

/// Android only: it relies on the media library's added time.
class OrderedCopyButton extends ConsumerWidget {
  const OrderedCopyButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(mediaQueueProvider.select((q) => q.root != null));
    if (!loaded || !ref.watch(mediaPlatformProvider).canWriteExif) {
      return const SizedBox.shrink();
    }
    // Named after the problem, so it reads without knowing the feature.
    return PopupMenuButton<void>(
      tooltip: 'More options',
      itemBuilder: (_) => [
        PopupMenuItem(
          onTap: () => confirmAndCopyInOrder(context, ref),
          child: const _MenuLabel(),
        ),
      ],
    );
  }
}

class _MenuLabel extends StatelessWidget {
  const _MenuLabel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Wrong order in another app?'),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Make a second copy, added oldest first.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
