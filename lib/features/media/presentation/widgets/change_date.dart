import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/media/application/preview_filter.dart';
import 'package:chronofix/features/media/domain/date_edit.dart';
import 'package:chronofix/features/media/presentation/widgets/duration_dialog.dart';
import 'package:chronofix/features/media/presentation/widgets/pickers.dart';
import 'package:chronofix/features/settings/application/settings_controller.dart';

enum _Method {
  oneByOne('One by one', Icons.format_list_numbered_rounded),
  dateTime('Same date & time', Icons.event_rounded),
  date('Same date, keep times', Icons.today_rounded),
  time('Same time, keep dates', Icons.schedule_rounded),
  sequence('Count up from a date', Icons.trending_up_rounded),
  shift('Add or subtract time', Icons.more_time_rounded),
  keepGaps('New start, keep gaps', Icons.compare_arrows_rounded),
  fileDate('Copy file date into photo', Icons.save_as_rounded);

  const _Method(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Asks how to change the selected files, then stages the result for review.
Future<void> showChangeDate(BuildContext context, WidgetRef ref) async {
  final canWriteExif = ref.read(mediaPlatformProvider).canWriteExif;
  final method = await showModalBottomSheet<_Method>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => ListView(
      shrinkWrap: true,
      children: [
        for (final m in _Method.values)
          if (m != _Method.fileDate || canWriteExif)
            ListTile(
              leading: Icon(m.icon),
              title: Text(m.label),
              onTap: () => Navigator.of(ctx).pop(m),
            ),
      ],
    ),
  );
  if (method == null || !context.mounted) return;

  final queue = ref.read(mediaQueueProvider.notifier);
  final firstYear = ref.read(settingsProvider).minValidYear;
  final selected = ref
      .read(visibleItemsProvider)
      .where((i) => i.selected)
      .toList();

  Future<Duration?> askDuration(String title, {bool subtract = false}) =>
      showDialog<Duration>(
        context: context,
        builder: (_) => DurationDialog(title: title, allowSubtract: subtract),
      );

  DateEdit? edit;
  switch (method) {
    case _Method.oneByOne:
      for (final item in selected) {
        final value = await pickDateTime(
          context,
          firstYear: firstYear,
          initial: item.proposedDate ?? item.fileModified,
          title: item.name,
        );
        // Cancel stops here; earlier files stay staged.
        if (value == null || !context.mounted) return;
        queue.stage(SetDateTime(value), onlyPath: item.path);
      }
    case _Method.dateTime:
      final value = await pickDateTime(context, firstYear: firstYear);
      if (value != null) edit = SetDateTime(value);
    case _Method.date:
      final day = await pickDay(context, firstYear: firstYear);
      if (day != null) edit = SetDate(day);
    case _Method.time:
      final time = await pickTime(context);
      if (time != null) edit = SetTime(time.hour, time.minute);
    case _Method.sequence:
      final start = await pickDateTime(context, firstYear: firstYear);
      if (start == null || !context.mounted) return;
      final step = await askDuration('Gap between files');
      if (step != null) edit = Sequence(start, step);
    case _Method.shift:
      final offset = await askDuration('Change by', subtract: true);
      if (offset != null) edit = Shift(offset);
    case _Method.keepGaps:
      final start = await pickDateTime(
        context,
        firstYear: firstYear,
        title: 'Date of the earliest file',
      );
      if (start != null) edit = MoveEarliestTo(start);
    case _Method.fileDate:
      if (!selected.any((i) => i.supportsExif)) {
        showMessage(context, 'Only JPG, PNG and WebP photos support this.');
        return;
      }
      final settings = ref.read(settingsProvider);
      await ref
          .read(settingsProvider.notifier)
          .save(settings.copyWith(writeExif: true));
      queue.stageFileDates();
  }
  if (edit != null) queue.stage(edit);
}
