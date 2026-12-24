import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/text/plural.dart';
import 'package:chronofix/features/media/presentation/widgets/error_banner.dart';
import 'package:chronofix/app/shell_tab.dart';
import 'package:chronofix/core/platform/ensure_storage_access.dart';
import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/core/widgets/empty_state.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/application/preview_filter.dart';
import 'package:chronofix/features/media/presentation/widgets/apply_sheet.dart';
import 'package:chronofix/features/media/presentation/widgets/change_date.dart';
import 'package:chronofix/features/media/presentation/widgets/media_details.dart';
import 'package:chronofix/features/media/presentation/widgets/media_tile.dart';
import 'package:chronofix/features/media/presentation/widgets/ordered_copy_button.dart';

class FilesScreen extends ConsumerWidget {
  const FilesScreen({super.key});

  Future<void> _apply(BuildContext context, WidgetRef ref) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const ApplySheet(),
    );
    if (confirmed != true || !context.mounted) return;
    if (!await ensureStorageAccess(context, ref) || !context.mounted) return;
    try {
      final result = await ref
          .read(mediaQueueProvider.notifier)
          .applySelected();
      if (result == null || !context.mounted) return;
      final summary = [
        if (result.cancelled) 'Cancelled.',
        '${fileCount(result.updated)} updated.',
        if (result.failed > 0)
          '${result.failed} failed. See the activity log in History.',
      ];
      // Offer the copies when the user can check the order in other apps.
      if (result.updated > 0 &&
          !result.cancelled &&
          ref.read(mediaPlatformProvider).canWriteExif) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${summary.join(' ')} Wrong order in another app?'),
              showCloseIcon: true,
              action: SnackBarAction(
                label: 'Fix order',
                onPressed: () {
                  if (context.mounted) confirmAndCopyInOrder(context, ref);
                },
              ),
            ),
          );
      } else {
        showMessage(context, summary.join(' '));
      }
    } catch (e) {
      if (context.mounted) showMessage(context, 'Could not save: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(mediaQueueProvider);
    if (queue.items.isEmpty) {
      return EmptyState(
        icon: Icons.photo_library_outlined,
        title: 'No files yet',
        action: FilledButton(
          onPressed: () =>
              ref.read(shellTabProvider.notifier).open(ShellTab.home),
          child: const Text('Choose a task'),
        ),
      );
    }
    final controller = ref.read(mediaQueueProvider.notifier);
    final visible = ref.watch(visibleItemsProvider);
    final filter = ref.watch(previewQueryProvider);
    final selected = visible.where((i) => i.selected).length;
    final applicable = ref.watch(applicableCountProvider);
    final allSelected = visible.every((i) => i.selected || !i.isSelectable);

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: ScanErrorBanner(),
        ),
        // Only offer filters that would show something.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              for (final value in PreviewFilter.values)
                if (value == filter ||
                    value.status == null ||
                    queue.countOf(value.status!) > 0)
                  ChoiceChip(
                    label: Text(
                      '${value.label} ${value.status == null ? queue.items.length : queue.countOf(value.status!)}',
                    ),
                    selected: filter == value,
                    onSelected: (_) =>
                        ref.read(previewQueryProvider.notifier).set(value),
                  ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Expanded(child: Text('$selected selected')),
              TextButton(
                onPressed: allSelected
                    ? controller.clearSelection
                    : controller.selectAll,
                child: Text(allSelected ? 'Select none' : 'Select all'),
              ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No files in this filter'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    return MediaTile(
                      key: ValueKey(item.path),
                      item: item,
                      onToggle: () => controller.toggleSelection(item.path),
                      onOpen: () => showMediaDetails(context, ref, item),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: selected > 0
                      ? () => showChangeDate(context, ref)
                      : null,
                  child: const Text('Change date'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: applicable > 0 ? () => _apply(context, ref) : null,
                  child: Text('Save ($applicable)'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
