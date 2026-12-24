import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/core/theme/app_colors.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/core/widgets/empty_state.dart';
import 'package:chronofix/features/activity/application/activity_log.dart';
import 'package:chronofix/features/activity/domain/log_entry.dart';

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Activity log')),
    body: const SafeArea(child: ActivityLogView()),
  );
}

class ActivityLogView extends ConsumerWidget {
  const ActivityLogView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(activityLogProvider);
    if (logs.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'No activity yet',
      );
    }
    final colors = context.statusColors;
    final format = DateFormat('yyyy-MM-dd HH:mm:ss');
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {
              final log = ref.read(activityLogProvider.notifier);
              log.clear();
              showUndo(context, 'Log cleared.', () => log.restore(logs));
            },
            icon: const Icon(Icons.clear_all_rounded, size: 18),
            label: const Text('Clear logs'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: logs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final log = logs[index];
              final (icon, color) = switch (log.level) {
                LogLevel.success => (
                  Icons.check_circle_outline,
                  colors.success,
                ),
                LogLevel.warning => (
                  Icons.warning_amber_rounded,
                  colors.warning,
                ),
                LogLevel.error => (Icons.error_outline_rounded, colors.danger),
                LogLevel.info => (Icons.info_outline_rounded, colors.info),
              };
              return Card(
                child: ListTile(
                  dense: true,
                  leading: Icon(icon, color: color, size: 20),
                  title: Text(log.message),
                  subtitle: Text(format.format(log.timestamp)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
