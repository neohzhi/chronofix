import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/features/activity/domain/log_entry.dart';

final activityLogProvider = NotifierProvider<ActivityLog, List<LogEntry>>(
  ActivityLog.new,
);

/// In-memory log of this app session, newest first.
class ActivityLog extends Notifier<List<LogEntry>> {
  static const int _capacity = 500;

  @override
  List<LogEntry> build() => const [];

  void add(LogEntry entry) => state = [entry, ...state.take(_capacity - 1)];

  void write(LogLevel level, String message) =>
      add(LogEntry(timestamp: DateTime.now(), level: level, message: message));

  void clear() => state = const [];

  /// Puts cleared entries back behind anything logged since.
  void restore(List<LogEntry> entries) =>
      state = [...state, ...entries].take(_capacity).toList();
}
