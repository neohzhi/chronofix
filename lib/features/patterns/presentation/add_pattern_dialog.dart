import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/features/patterns/application/patterns_controller.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';

/// Pops the new pattern, or `null` when cancelled.
class AddPatternDialog extends ConsumerStatefulWidget {
  const AddPatternDialog({super.key});

  @override
  ConsumerState<AddPatternDialog> createState() => _AddPatternDialogState();
}

class _AddPatternDialogState extends ConsumerState<AddPatternDialog> {
  final _label = TextEditingController();
  final _regex = TextEditingController();
  final _example = TextEditingController();
  var _hasTime = true;
  var _isUtc = false;
  String? _regexError;
  String? _exampleError;

  @override
  void dispose() {
    _label.dispose();
    _regex.dispose();
    _example.dispose();
    super.dispose();
  }

  void _save() {
    final parser = ref.read(filenameParserProvider);
    final source = _regex.text.trim();
    final example = _example.text.trim();
    final regexError = parser.validateRegex(source);
    final label = _label.text.trim();
    final pattern = FilenamePattern(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      label: label.isEmpty ? 'Custom rule' : label,
      regexSource: source,
      example: example,
      isCustom: true,
      hasTime: _hasTime,
      isUtc: _isUtc,
    );
    // An example that yields no date means the rule would never work.
    final failsExample =
        regexError == null &&
        example.isNotEmpty &&
        parser.parse(example, patterns: [pattern]) == null;
    if (regexError != null || failsExample) {
      setState(() {
        _regexError = regexError;
        _exampleError = failsExample
            ? 'The regex finds no valid date in this name'
            : null;
      });
      return;
    }
    Navigator.of(context).pop(pattern);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add regex rule'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _label,
            decoration: const InputDecoration(
              labelText: 'Label',
              hintText: 'e.g. GoPro Clip',
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _regex,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: 'Regex',
              helperText: 'Named groups: y, m, d, H, M, S',
              hintText: r'(?<y>\d{4})_(?<m>\d{2})_(?<d>\d{2})',
              errorText: _regexError,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _example,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: 'Example filename',
              hintText: 'clip_2024_08_15.mp4',
              errorText: _exampleError,
              errorMaxLines: 2,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Includes time'),
            value: _hasTime,
            onChanged: (v) => setState(() => _hasTime = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Timestamp is UTC'),
            value: _isUtc,
            onChanged: (v) => setState(() => _isUtc = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
