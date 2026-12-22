import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/app/shell_tab.dart';
import 'package:chronofix/core/platform/ensure_storage_access.dart';
import 'package:chronofix/core/theme/app_colors.dart';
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
    // Captured first: this screen may be gone when the scan finishes.
    final tabs = ref.read(shellTabProvider.notifier);
    if (await ref.read(mediaQueueProvider.notifier).pickFolder(strategy)) {
      tabs.open(ShellTab.files);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final error = ref.watch(mediaQueueProvider.select((q) => q.error));

    Widget tile(
      FixStrategy strategy,
      IconData icon,
      Color color,
      String title,
      String caption,
    ) => Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _start(context, ref, strategy),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Widget row(List<Widget> tiles) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: tiles,
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('Choose a task', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.md),
        row([
          tile(
            FixStrategy.metadataThenFilename,
            Icons.auto_fix_high_rounded,
            colors.success,
            'Auto fix',
            'Recommended',
          ),
          tile(
            FixStrategy.manual,
            Icons.edit_calendar_rounded,
            colors.warning,
            'Edit dates',
            'Set them yourself',
          ),
        ]),
        const SizedBox(height: AppSpacing.md),
        row([
          tile(
            FixStrategy.filenameOnly,
            Icons.chat_rounded,
            colors.info,
            'WhatsApp & social',
            'Date from name',
          ),
          tile(
            FixStrategy.googleTakeout,
            Icons.cloud_download_rounded,
            colors.special,
            'Google Takeout',
            'Uses .json files',
          ),
        ]),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: Icon(Icons.error_outline_rounded, color: colors.danger),
              title: Text(error, style: theme.textTheme.bodySmall),
              trailing: IconButton(
                tooltip: 'Dismiss',
                onPressed: ref.read(mediaQueueProvider.notifier).dismissError,
                icon: const Icon(Icons.close, size: 18),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
