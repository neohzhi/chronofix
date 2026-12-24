import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_colors.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';

/// The last scan problem, shown wherever a scan can be started.
class ScanErrorBanner extends ConsumerWidget {
  const ScanErrorBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(mediaQueueProvider.select((q) => q.error));
    if (error == null) return const SizedBox.shrink();
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.error_outline_rounded,
          color: context.statusColors.danger,
        ),
        title: Text(error, style: Theme.of(context).textTheme.bodySmall),
        trailing: IconButton(
          tooltip: 'Dismiss',
          onPressed: ref.read(mediaQueueProvider.notifier).dismissError,
          icon: const Icon(Icons.close, size: 18),
        ),
      ),
    );
  }
}
