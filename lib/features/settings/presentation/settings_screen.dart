import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/platform/media_platform.dart';
import 'package:chronofix/core/widgets/confirm_dialog.dart';
import 'package:chronofix/core/constants/legal_copy.dart';
import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/features/legal/presentation/legal_document_screen.dart';
import 'package:chronofix/features/patterns/presentation/patterns_screen.dart';
import 'package:chronofix/features/settings/application/settings_controller.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _rule = TextEditingController();

  @override
  void dispose() {
    _rule.dispose();
    super.dispose();
  }

  Future<void> _save(AppSettings settings) =>
      ref.read(settingsProvider.notifier).save(settings);

  void _addRule() {
    final rule = _rule.text.trim();
    if (rule.isEmpty) return;
    final settings = ref.read(settingsProvider);
    if (!settings.ignorePatterns.contains(rule)) {
      _save(
        settings.copyWith(ignorePatterns: [...settings.ignorePatterns, rule]),
      );
    }
    _rule.clear();
  }

  void _removeRule(String rule) {
    final settings = ref.read(settingsProvider);
    _save(
      settings.copyWith(
        ignorePatterns: [
          for (final r in settings.ignorePatterns)
            if (r != rule) r,
        ],
      ),
    );
    showUndo(context, 'Removed "$rule".', () {
      if (!mounted) return;
      final current = ref.read(settingsProvider);
      if (current.ignorePatterns.contains(rule)) return;
      _save(
        current.copyWith(ignorePatterns: [...current.ignorePatterns, rule]),
      );
    });
  }

  /// A dropdown row. The saved value is always offered, even if it is not one
  /// of the presets, which would otherwise crash the dropdown.
  Widget _choice(
    String title,
    String? subtitle,
    int value,
    List<int> presets,
    String Function(int) label,
    AppSettings Function(int) update,
  ) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: DropdownButton<int>(
        value: value,
        items: [
          for (final v in {...presets, value}.toList()..sort())
            DropdownMenuItem(value: v, child: Text(label(v))),
        ],
        onChanged: (v) {
          if (v != null) _save(update(v));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
      child: Text(title, style: theme.textTheme.titleSmall),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Card(
              child: ListTile(
                title: const Text('File name rules'),
                leading: const Icon(Icons.text_fields_rounded),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PatternsScreen(),
                  ),
                ),
              ),
            ),
            section('Appearance'),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (v) =>
                  _save(settings.copyWith(themeMode: v.first)),
            ),
            section('Saving'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Backup for Undo'),
                    value: settings.createBackupBeforeApply,
                    onChanged: (v) =>
                        _save(settings.copyWith(createBackupBeforeApply: v)),
                  ),
                  if (ref.watch(mediaPlatformProvider).canWriteExif)
                    SwitchListTile(
                      title: const Text('Save date inside photos and videos'),
                      subtitle: const Text(
                        'Helps galleries sort by the new date',
                      ),
                      value: settings.writeExif,
                      onChanged: (v) => _save(settings.copyWith(writeExif: v)),
                    ),
                  SwitchListTile(
                    title: const Text('Camera used UTC time'),
                    value: settings.timezoneMode == TimezoneMode.utc,
                    onChanged: (v) => _save(
                      settings.copyWith(
                        timezoneMode: v ? TimezoneMode.utc : TimezoneMode.local,
                      ),
                    ),
                  ),
                  _choice(
                    'Oldest valid year',
                    null,
                    settings.minValidYear,
                    const [1975, 1985, 1990, 1995, 2000, 2010],
                    (y) => '$y',
                    (y) => settings.copyWith(minValidYear: y),
                  ),
                  _choice(
                    'Time for date-only names',
                    null,
                    settings.fallbackHour,
                    const [0, 6, 9, 12, 18, 21],
                    (h) => '${h.toString().padLeft(2, '0')}:00',
                    (h) => settings.copyWith(fallbackHour: h),
                  ),
                ],
              ),
            ),
            section('Ignore list'),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _rule,
                    onSubmitted: (_) => _addRule(),
                    decoration: const InputDecoration(
                      labelText: 'Folder or pattern to skip',
                      hintText: 'e.g. Stickers or *thumb*',
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(onPressed: _addRule, child: const Text('Add')),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final rule in settings.ignorePatterns)
                  InputChip(
                    label: Text(rule),
                    onDeleted: () => _removeRule(rule),
                  ),
              ],
            ),
            section('Privacy & Legal'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Privacy Policy'),
                    subtitle: const Text('Offline-first. No ads or tracking.'),
                    leading: const Icon(Icons.privacy_tip_outlined),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LegalDocumentScreen(
                          type: LegalDocumentType.privacyPolicy,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Terms of Service'),
                    leading: const Icon(Icons.description_outlined),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LegalDocumentScreen(
                          type: LegalDocumentType.termsOfService,
                        ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Support'),
                    subtitle: const Text(LegalCopy.contactEmail),
                    leading: const Icon(Icons.mail_outline_rounded),
                    trailing: const Icon(Icons.copy_outlined),
                    onTap: () async {
                      await Clipboard.setData(
                        const ClipboardData(text: LegalCopy.contactEmail),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Support email copied.')),
                      );
                    },
                  ),
                  ListTile(
                    title: const Text('Version'),
                    subtitle: const Text(
                      '${LegalCopy.appName} ${LegalCopy.appVersion}',
                    ),
                    leading: const Icon(Icons.info_outline_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
