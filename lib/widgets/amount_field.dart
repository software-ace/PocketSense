import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../utils/format.dart';
import '../utils/math_expr.dart';

/// Required text field for a JOD amount, labelled the same way [formatMoney]
/// prints one. Read it back with [filsFromInput]. Inside a [Form], it reports
/// an empty or non-positive amount when the form is validated, and then
/// what [check] says about the amount in fils (an error, or null if fine).
///
/// The field also accepts an arithmetic expression, such as `120 + 45 + 300`
/// (see [evaluateExpression]): while typing, the evaluated result shows under
/// the field, and an expression that does not resolve — or divides by zero —
/// fails validation.
class AmountField extends StatefulWidget {
  const AmountField({super.key, required this.controller, required this.label, this.autofocus = false, this.onSubmitted, this.helperText, this.check});

  final TextEditingController controller;
  final String label;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final String? helperText;
  final String? Function(int fils)? check;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(covariant AmountField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_rebuild);
      widget.controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final affix = currencyAffix();
    final l = context.l10n;
    final text = widget.controller.text;
    final expr = isExpression(text);
    String? helper = widget.helperText;
    TextStyle? helperStyle;
    if (expr) {
      final r = evaluateExpression(text);
      if (r.fils != null) {
        helper = '= ${amountToInput(r.fils!)}';
        helperStyle = const TextStyle(color: Color(0xFF0E7A5F), fontWeight: FontWeight.w600);
      } else if (text.trim().isNotEmpty) {
        helper = r.error == ExprError.divideByZero ? l.divideByZero : l.expressionInvalid;
        helperStyle = const TextStyle(color: Color(0xFFB3261E));
      }
    }
    return TextFormField(
      controller: widget.controller,
      autofocus: widget.autofocus,
      onFieldSubmitted: widget.onSubmitted,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      // Only what filsFromInput reads: Latin, Arabic-Indic and Persian digits,
      // the Latin and Arabic decimal and thousands separators, and the
      // operators and parentheses of an expression.
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹.,٫٬ +\\-*/()×÷−]'))],
      decoration: InputDecoration(
          labelText: widget.label,
          prefixText: affix.prefix,
          suffixText: affix.suffix,
          helperText: helper,
          helperStyle: helperStyle,
          errorMaxLines: 2),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return l.enterAmount;
        final expr = isExpression(v);
        final r = expr ? evaluateExpression(v) : null;
        final fils = expr ? r!.fils : parseAmount(v);
        if (fils == null) {
          return expr ? (r!.error == ExprError.divideByZero ? l.divideByZero : l.expressionInvalid) : l.enterPositiveAmount(appCurrency.decimals);
        }
        if (fils <= 0) return l.enterPositiveAmount(appCurrency.decimals);
        return widget.check?.call(fils);
      },
    );
  }
}
