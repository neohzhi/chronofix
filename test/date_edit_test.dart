import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/media/domain/date_edit.dart';

void main() {
  final current = [DateTime(2024, 3, 2, 8, 30), DateTime(2024, 3, 5, 17, 45)];

  test('same date and time', () {
    final value = DateTime(2020, 1, 1, 9);
    expect(SetDateTime(value).apply(current), [value, value]);
  });

  test('same date keeps each time', () {
    expect(SetDate(DateTime(2020, 6, 7)).apply(current), [
      DateTime(2020, 6, 7, 8, 30),
      DateTime(2020, 6, 7, 17, 45),
    ]);
  });

  test('same time keeps each date', () {
    expect(const SetTime(12, 0).apply(current), [
      DateTime(2024, 3, 2, 12),
      DateTime(2024, 3, 5, 12),
    ]);
  });

  test('sequence counts up', () {
    final start = DateTime(2024, 1, 1);
    expect(Sequence(start, const Duration(minutes: 1)).apply(current), [
      start,
      DateTime(2024, 1, 1, 0, 1),
    ]);
  });

  test('shift subtracts', () {
    expect(const Shift(Duration(hours: -1)).apply(current).first.hour, 7);
  });

  test('new start keeps the gaps', () {
    final result = MoveEarliestTo(DateTime(2025, 1, 1)).apply(current);
    expect(result.first, DateTime(2025, 1, 1));
    expect(
      result.last.difference(result.first),
      current.last.difference(current.first),
    );
  });
}
