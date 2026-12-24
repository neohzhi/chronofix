import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/core/job/cancellation_token.dart';

/// Progress of the single long-running task (scan, apply or restore).
class Job {
  const Job({required this.label, this.done = 0, this.total = 0});

  final String label;
  final int done;
  final int total;
}

final jobProvider = NotifierProvider<JobController, Job?>(JobController.new);

/// Guarantees that only one file operation runs at a time.
class JobController extends Notifier<Job?> {
  CancellationToken? _token;

  @override
  Job? build() => null;

  /// Returns `null` without running [task] when another job is active.
  Future<T?> run<T>(
    String label,
    Future<T> Function(
      CancellationToken token,
      void Function(int done, int total) onProgress,
    )
    task,
  ) async {
    if (state != null) return null;
    final token = _token = CancellationToken();
    state = Job(label: label);
    try {
      return await task(
        token,
        (done, total) => state = Job(label: label, done: done, total: total),
      );
    } finally {
      _token = null;
      state = null;
    }
  }

  void cancel() => _token?.cancel();
}
