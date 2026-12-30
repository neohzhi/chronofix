import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

final DateFormat shortDateTime = DateFormat('d MMM yyyy, HH:mm');

Future<DateTime?> pickDay(
  BuildContext context, {
  DateTime? initial,
  String? title,
}) {
  // Old scans need old years; "Oldest valid year" only flags them.
  final first = DateTime(1902);
  final last = DateTime(DateTime.now().year + 2, 12, 31);
  var start = initial ?? DateTime.now();
  // The date picker asserts if the initial date is outside its range.
  if (start.isBefore(first)) start = first;
  if (start.isAfter(last)) start = last;
  return showDatePicker(
    context: context,
    initialDate: start,
    firstDate: first,
    lastDate: last,
    helpText: title,
  );
}

Future<TimeOfDay?> pickTime(
  BuildContext context, {
  DateTime? initial,
  String? title,
}) => showTimePicker(
  context: context,
  initialTime: TimeOfDay.fromDateTime(initial ?? DateTime.now()),
  helpText: title,
);

Future<DateTime?> pickDateTime(
  BuildContext context, {
  DateTime? initial,
  String? title,
}) async {
  final day = await pickDay(context, initial: initial, title: title);
  if (day == null || !context.mounted) return null;
  final time = await pickTime(context, initial: initial, title: title);
  if (time == null) return null;
  return DateTime(day.year, day.month, day.day, time.hour, time.minute);
}
