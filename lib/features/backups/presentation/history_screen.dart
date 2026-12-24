import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/text/plural.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/core/platform/ensure_storage_access.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/core/widgets/empty_state.dart';
import 'package:chronofix/features/backups/application/backup_actions.dart';
import 'package:chronofix/features/backups/application/backup_sessions.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';
import 'package:chronofix/features/media/domain/fix_strategy.dart';
import 'package:chronofix/features/media/presentation/widgets/pickers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    BackupSessionSummary session,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Undo this change?',
      message: [
        'Old dates return for ${fileCount(session.fileCount)}.',
        if (ref.read(mediaQueueProvider).hasUnsavedEdits)
          'Unsaved date changes will be discarded.',
      ].join(' '),
      confirmLabel: 'Undo',
    );
    if (!confirmed || !context.mounted) return;
    if (!await ensureStorageAccess(context, ref) || !context.mounted) return;
    try {
      final result = await ref
          .read(backupActionsProvider)
          .restore(session.sessionId);
      if (result == null || !context.mounted) return;
      showMessage(
        context,
        '${result.cancelled ? 'Cancelled. ' : ''}'
        'Restored ${fileCount(result.updated)}, ${result.failed} failed.',
      );
    } catch (e) {
      if (context.mounted) showMessage(context, 'Restore failed: $e');
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    BackupSessionSummary session,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete backup?',
      message: 'You can no longer undo this change.',
      confirmLabel: 'Delete',
    );
    if (confirmed && context.mounted) {
      await ref.read(backupActionsProvider).delete(session.sessionId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(backupSessionsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load backups',
            message: '$error',
            action: FilledButton(
              onPressed: () => ref.invalidate(backupSessionsProvider),
              child: const Text('Try again'),
            ),
          ),
          data: (sessions) => sessions.isEmpty
              ? const EmptyState(
                  icon: Icons.history_rounded,
                  title: 'No changes yet',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: sessions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    return Card(
                      child: ListTile(
                        title: Text(
                          '${FixStrategy.labelFor(session.operationType)}, '
                          '${fileCount(session.fileCount)}',
                        ),
                        subtitle: Text(
                          shortDateTime.format(session.operationDate),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () => _restore(context, ref, session),
                              child: const Text('Undo'),
                            ),
                            PopupMenuButton<void>(
                              tooltip: 'More options',
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  onTap: () => _delete(context, ref, session),
                                  child: const Text('Delete backup'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
  }
}
