import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/domain/fix_strategy.dart';

/// Re-reads the loaded folder using another date source.
class DateSourceMenu extends ConsumerWidget {
  const DateSourceMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(mediaQueueProvider.select((q) => q.strategy));
    final loaded = ref.watch(mediaQueueProvider.select((q) => q.root != null));
    if (!loaded) return const SizedBox.shrink();
    return PopupMenuButton<FixStrategy>(
      tooltip: 'Date source',
      icon: const Icon(Icons.tune_rounded),
      initialValue: current,
      onSelected: (strategy) async {
        final queue = ref.read(mediaQueueProvider);
        if (queue.hasUnsavedEdits) {
          final discard = await showConfirmDialog(
            context,
            title: 'Discard your date changes?',
            message: 'The folder is read again.',
            confirmLabel: 'Discard',
          );
          if (!discard || !context.mounted) return;
        }
        await ref.read(mediaQueueProvider.notifier).rescan(strategy);
      },
      itemBuilder: (_) => [
        for (final strategy in FixStrategy.values)
          CheckedPopupMenuItem(
            value: strategy,
            checked: strategy == current,
            child: Text(strategy.label),
          ),
      ],
    );
  }
}
