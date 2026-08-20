import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_theme.dart';

/// Quantity input plus quick-add chips.
///
/// The controller is owned here and never driven from bloc state, so a price
/// tick landing mid-typing cannot move the caret. The field only reports text
/// upward; all parsing and validation happen in the domain.
class QuantityField extends StatefulWidget {
  const QuantityField({
    super.key,
    required this.onChanged,
    required this.errorText,
    required this.helperText,
  });

  final ValueChanged<String> onChanged;
  final String? errorText;
  final String helperText;

  @override
  State<QuantityField> createState() => _QuantityFieldState();
}

class _QuantityFieldState extends State<QuantityField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _bump(int amount) {
    final int current = int.tryParse(_controller.text.trim()) ?? 0;
    final int next = current + amount;
    _controller.text = next.toString();
    _controller.selection =
        TextSelection.collapsed(offset: _controller.text.length);
    widget.onChanged(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'QUANTITY',
          style: AppTextStyles.caption
              .copyWith(color: AppColors.textFaint, letterSpacing: 1),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          autofocus: false,
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          // Fractional and negative input is *allowed through* the keyboard so
          // the domain can reject it with a readable message, rather than the
          // field silently swallowing the keystroke.
          inputFormatters: <TextInputFormatter>[
            LengthLimitingTextInputFormatter(10),
          ],
          style: AppTextStyles.price.copyWith(fontSize: 18),
          decoration: InputDecoration(
            hintText: 'Number of shares',
            errorText: widget.errorText,
            helperText: widget.errorText == null ? widget.helperText : null,
            helperStyle: AppTextStyles.caption
                .copyWith(color: AppColors.textSecondary),
            errorStyle: AppTextStyles.caption.copyWith(color: AppColors.down),
          ),
          onChanged: widget.onChanged,
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            for (final int amount in <int>[1, 5, 10, 50])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  onPressed: () => _bump(amount),
                  label: Text('+$amount', style: AppTextStyles.caption),
                  backgroundColor: AppColors.surfaceRaised,
                  side: const BorderSide(color: AppColors.border),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            const Spacer(),
            TextButton(
              onPressed: () {
                _controller.clear();
                widget.onChanged('');
              },
              child: const Text('Clear'),
            ),
          ],
        ),
      ],
    );
  }
}
