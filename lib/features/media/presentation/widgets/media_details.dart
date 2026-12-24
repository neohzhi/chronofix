import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_colors.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/domain/date_edit.dart';
import 'package:chronofix/features/media/domain/media_item.dart';
import 'package:chronofix/features/media/presentation/widgets/pickers.dart';
import 'package:chronofix/features/settings/application/settings_controller.dart';

/// Everything about one file, shown only when asked for.
Future<void> showMediaDetails(
  BuildContext context,
  WidgetRef ref,
  MediaItem item,
) async {
  final edit = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) {
      Widget line(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 96, child: Text(label)),
            Expanded(child: Text(value)),
          ],
        ),
      );
      // The sheet's useSafeArea leaves the bottom gesture area to its content.
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(item.name, style: Theme.of(ctx).textTheme.titleMedium),
              line('File date', shortDateTime.format(item.fileModified)),
              if (item.exifDateTimeOriginal case final taken?)
                line('Photo date', shortDateTime.format(taken)),
              if (item.proposedDate case final proposed?) ...[
                line('New date', shortDateTime.format(proposed)),
                line('From', item.dateSource.label),
              ],
              for (final note in [?item.errorMessage, ...item.warnings])
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    note,
                    style: TextStyle(color: ctx.statusColors.warning),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              if (item.isSelectable)
                FilledButton.icon(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  icon: const Icon(Icons.edit_calendar_rounded),
                  label: const Text('Set date'),
                ),
            ],
          ),
        ),
      );
    },
  );
  if (edit != true || !context.mounted) return;
  final value = await pickDateTime(
    context,
    firstYear: ref.read(settingsProvider).minValidYear,
    initial: item.proposedDate ?? item.fileModified,
  );
  if (value != null) {
    ref
        .read(mediaQueueProvider.notifier)
        .stage(SetDateTime(value), onlyPath: item.path);
  }
}
