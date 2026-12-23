import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/features/media/presentation/widgets/error_banner.dart';
import 'package:chronofix/app/shell_tab.dart';
import 'package:chronofix/core/platform/ensure_storage_access.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/domain/fix_strategy.dart';

/// One tap per task: choose what to do, then choose a folder.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    FixStrategy strategy,
  ) async {
    if (!await ensureStorageAccess(context, ref) || !context.mounted) return;
    if (ref.read(mediaQueueProvider).hasUnsavedEdits) {
      final discard = await showConfirmDialog(
        context,
        title: 'Discard your date changes?',
        message: 'Opening a folder replaces the current list.',
        confirmLabel: 'Discard',
      );
      if (!discard || !context.mounted) return;
    }
    // Captured first: this screen may be gone when the scan finishes.
    final tabs = ref.read(shellTabProvider.notifier);
    if (await ref.read(mediaQueueProvider.notifier).pickFolder(strategy)) {
      tabs.open(ShellTab.files);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ListTile task(
      FixStrategy strategy,
      IconData icon,
      String title,
      String caption,
    ) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(caption),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _start(context, ref, strategy),
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('Choose a task', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: ListTile.divideTiles(
              context: context,
              tiles: [
                task(
                  FixStrategy.metadataThenFilename,
                  Icons.event_available_rounded,
                  'Auto fix',
                  'Recommended. Photo data first, then the file name.',
                ),
                task(
                  FixStrategy.filenameOnly,
                  Icons.chat_rounded,
                  'WhatsApp & social',
                  'Takes the date from the file name.',
                ),
                task(
                  FixStrategy.googleTakeout,
                  Icons.cloud_download_rounded,
                  'Google Takeout',
                  'Takes the date from the .json files.',
                ),
                task(
                  FixStrategy.metaExport,
                  Icons.groups_rounded,
                  'Facebook and Instagram',
                  'Takes the date from a JSON data export.',
                ),
                task(
                  FixStrategy.manual,
                  Icons.edit_calendar_rounded,
                  'Edit dates',
                  'Set them yourself.',
                ),
              ],
            ).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const ScanErrorBanner(),
      ],
    );
  }
}
