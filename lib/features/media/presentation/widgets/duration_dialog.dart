import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_tokens.dart';

enum _Unit {
  seconds('Seconds', Duration(seconds: 1)),
  minutes('Minutes', Duration(minutes: 1)),
  hours('Hours', Duration(hours: 1)),
  days('Days', Duration(days: 1));

  const _Unit(this.label, this.size);

  final String label;
  final Duration size;
}

/// Pops a duration, negative for "Subtract", or `null` when cancelled.
class DurationDialog extends StatefulWidget {
  const DurationDialog({
    super.key,
    required this.title,
    this.allowSubtract = false,
  });

  final String title;
  final bool allowSubtract;

  @override
  State<DurationDialog> createState() => _DurationDialogState();
}

class _DurationDialogState extends State<DurationDialog> {
  static const int _max = 100000;

  final _amount = TextEditingController(text: '1');
  late var _unit = widget.allowSubtract ? _Unit.hours : _Unit.minutes;
  var _sign = 1;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0 || amount > _max) {
      setState(() => _error = '1 to $_max');
      return;
    }
    Navigator.of(context).pop(_unit.size * (amount * _sign));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.allowSubtract) ...[
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('Add')),
                ButtonSegment(value: -1, label: Text('Subtract')),
              ],
              selected: {_sign},
              onSelectionChanged: (v) => setState(() => _sign = v.first),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    errorText: _error,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              DropdownButton<_Unit>(
                value: _unit,
                items: [
                  for (final unit in _Unit.values)
                    DropdownMenuItem(value: unit, child: Text(unit.label)),
                ],
                onChanged: (v) => setState(() => _unit = v ?? _unit),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('OK')),
      ],
    );
  }
}
