/// A manual change applied to the selected files, in list order.
sealed class DateEdit {
  const DateEdit();

  /// [current] holds each file's present best date.
  List<DateTime> apply(List<DateTime> current);
}

DateTime _join(DateTime date, DateTime time) => DateTime(
  date.year,
  date.month,
  date.day,
  time.hour,
  time.minute,
  time.second,
);

/// The same date and time for every file.
class SetDateTime extends DateEdit {
  const SetDateTime(this.value);

  final DateTime value;

  @override
  List<DateTime> apply(List<DateTime> current) =>
      List.filled(current.length, value);
}

/// New calendar day; each file keeps its time.
class SetDate extends DateEdit {
  const SetDate(this.date);

  final DateTime date;

  @override
  List<DateTime> apply(List<DateTime> current) => [
    for (final c in current) _join(date, c),
  ];
}

/// New clock time; each file keeps its day.
class SetTime extends DateEdit {
  const SetTime(this.hour, this.minute);

  final int hour;
  final int minute;

  @override
  List<DateTime> apply(List<DateTime> current) => [
    for (final c in current) DateTime(c.year, c.month, c.day, hour, minute),
  ];
}

/// First file gets [start], each following file one [step] later.
class Sequence extends DateEdit {
  const Sequence(this.start, this.step);

  final DateTime start;
  final Duration step;

  @override
  List<DateTime> apply(List<DateTime> current) => [
    for (var i = 0; i < current.length; i++) start.add(step * i),
  ];
}

/// Add or subtract the same amount.
class Shift extends DateEdit {
  const Shift(this.offset);

  final Duration offset;

  @override
  List<DateTime> apply(List<DateTime> current) => [
    for (final c in current) c.add(offset),
  ];
}

/// Moves the earliest file to [start] and keeps the gaps between files.
class MoveEarliestTo extends DateEdit {
  const MoveEarliestTo(this.start);

  final DateTime start;

  @override
  List<DateTime> apply(List<DateTime> current) {
    if (current.isEmpty) return const [];
    final earliest = current.reduce((a, b) => a.isBefore(b) ? a : b);
    return Shift(start.difference(earliest)).apply(current);
  }
}
