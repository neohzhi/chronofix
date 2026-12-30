import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_colors.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';

/// Offers to read the folder again. It never does so on its own, because that
/// would drop dates set by hand.
class SettingsChangedBanner extends ConsumerWidget {
  const SettingsChangedBanner({super.key});

  Future<void> _readAgain(BuildContext context, WidgetRef ref) async {
    if (ref.read(mediaQueueProvider).hasUnsavedEdits) {
      final discard = await showConfirmDialog(
        context,
        title: 'Discard your date changes?',
        message: 'The folder is read again.',
        confirmLabel: 'Discard',
      );
      if (!discard || !context.mounted) return;
    }
    await ref.read(mediaQueueProvider.notifier).rescan();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(scanOutdatedProvider)) return const SizedBox.shrink();
    return Card(
      child: ListTile(
        leading: Icon(Icons.sync_rounded, color: context.statusColors.warning),
        title: const Text('Settings changed'),
        trailing: TextButton(
          onPressed: () => _readAgain(context, ref),
          child: const Text('Read again'),
        ),
      ),
    );
  }
}
