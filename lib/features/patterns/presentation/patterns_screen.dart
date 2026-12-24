import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_colors.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/core/widgets/status_badge.dart';
import 'package:chronofix/features/patterns/application/patterns_controller.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';
import 'package:chronofix/features/patterns/presentation/add_pattern_dialog.dart';
import 'package:chronofix/features/settings/application/settings_controller.dart';

class PatternsScreen extends ConsumerStatefulWidget {
  const PatternsScreen({super.key});

  @override
  ConsumerState<PatternsScreen> createState() => _PatternsScreenState();
}

class _PatternsScreenState extends ConsumerState<PatternsScreen> {
  final _sample = TextEditingController(text: 'IMG-20230512-WA0001.jpg');

  @override
  void dispose() {
    _sample.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final created = await showDialog<FilenamePattern>(
      context: context,
      builder: (_) => const AddPatternDialog(),
    );
    if (created != null && mounted) {
      await ref.read(patternsProvider.notifier).add(created);
    }
  }

  Future<void> _delete(FilenamePattern pattern) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete rule?',
      message: '"${pattern.label}" will be removed.',
      confirmLabel: 'Delete',
    );
    if (confirmed && mounted) {
      await ref.read(patternsProvider.notifier).remove(pattern.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final patterns = ref.watch(patternsProvider);
    final settings = ref.watch(settingsProvider);
    final sample = _sample.text.trim();
    final match = ref
        .watch(filenameParserProvider)
        .parse(
          sample,
          patterns: patterns,
          fallbackHour: settings.fallbackHour,
          fallbackMinute: settings.fallbackMinute,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('File name rules')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            TextField(
              controller: _sample,
              autocorrect: false,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Test a filename',
                prefixIcon: Icon(Icons.science_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                label: match == null
                    ? 'No enabled rule matches'
                    : '${DateFormat('yyyy-MM-dd HH:mm:ss').format(match.date)} '
                          '(${match.patternLabel})',
                color: match == null ? colors.warning : colors.success,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Rules (${patterns.length})',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                FilledButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add rule'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final pattern in patterns)
              Padding(
                key: ValueKey(pattern.id),
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(pattern.label),
                        subtitle: pattern.example.isEmpty
                            ? null
                            : Text(pattern.example),
                        value: pattern.enabled,
                        onChanged: (_) => ref
                            .read(patternsProvider.notifier)
                            .toggle(pattern.id),
                      ),
                      if (pattern.isCustom)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => _delete(pattern),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('Delete'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
