import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/text/plural.dart';
import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/core/theme/app_colors.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/features/media/application/media_queue_controller.dart';
import 'package:chronofix/features/settings/application/settings_controller.dart';

/// Final confirmation. Pops `true` to save.
class ApplySheet extends ConsumerWidget {
  const ApplySheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final count = ref.watch(applicableCountProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Save new dates to ${fileCount(count)}?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (ref.watch(mediaPlatformProvider).canWriteExif)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Save date inside photos and videos'),
                subtitle: const Text('JPG, PNG, WebP. Videos: file date only.'),
                value: settings.writeExif,
                onChanged: (v) => ref
                    .read(settingsProvider.notifier)
                    .save(settings.copyWith(writeExif: v)),
              ),
            if (!settings.createBackupBeforeApply)
              Text(
                'Backup is off. This cannot be undone.',
                style: TextStyle(color: context.statusColors.warning),
              ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: count > 0
                  ? () => Navigator.of(context).pop(true)
                  : null,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
