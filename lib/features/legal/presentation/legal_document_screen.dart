import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/constants/legal_copy.dart';
import 'package:chronofix/core/theme/app_tokens.dart';

enum LegalDocumentType { privacyPolicy, termsOfService }

class LegalDocumentScreen extends StatelessWidget {
  const LegalDocumentScreen({super.key, required this.type});

  final LegalDocumentType type;

  String get _title => switch (type) {
    LegalDocumentType.privacyPolicy => LegalCopy.privacyPolicyTitle,
    LegalDocumentType.termsOfService => LegalCopy.termsOfServiceTitle,
  };

  List<LegalSection> get _sections => switch (type) {
    LegalDocumentType.privacyPolicy => LegalCopy.privacyPolicy,
    LegalDocumentType.termsOfService => LegalCopy.termsOfService,
  };

  String get _formattedDate =>
      DateFormat.yMMMMd('en_US').format(LegalCopy.lastUpdatedDate);

  String get _plainText => [
    '${LegalCopy.appName} — $_title',
    'Last updated: $_formattedDate',
    for (final section in _sections) '${section.heading}\n${section.body}',
  ].join('\n\n');

  Future<void> _copy(BuildContext context, String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            tooltip: 'Copy text',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () => _copy(context, _plainText, 'Copied to clipboard.'),
          ),
          IconButton(
            tooltip: 'Copy support email',
            icon: const Icon(Icons.mail_outline_rounded),
            onPressed: () =>
                _copy(context, LegalCopy.contactEmail, 'Support email copied.'),
          ),
        ],
      ),
      body: SafeArea(
        child: SelectionArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  'Last updated: $_formattedDate',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < _sections.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.lg),
                        Semantics(
                          header: true,
                          child: Text(
                            _sections[i].heading,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _sections[i].body,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
