import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/core/job/job_controller.dart';

/// Blocks the app while files are being processed; only Cancel stays active.
class JobOverlay extends ConsumerWidget {
  const JobOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(jobProvider);
    final theme = Theme.of(context);
    return PopScope(
      canPop: job == null,
      child: Stack(
        children: [
          child,
          if (job != null) ...[
            const ModalBarrier(dismissible: false, color: Colors.black45),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  job.total > 0
                                      ? '${job.label} (${job.done}/${job.total})'
                                      : job.label,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                              TextButton(
                                onPressed: ref
                                    .read(jobProvider.notifier)
                                    .cancel,
                                child: const Text('Cancel'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          LinearProgressIndicator(
                            value: job.total > 0 ? job.done / job.total : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
