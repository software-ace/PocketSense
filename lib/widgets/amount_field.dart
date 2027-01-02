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
///
/// With [allowAnyBalance] (an opening balance), empty, zero and negative
/// amounts are fine too.
class AmountField extends StatefulWidget {
  const AmountField({super.key, required this.controller, required this.label, this.autofocus = false, this.onSubmitted, this.helperText, this.check, this.allowAnyBalance = false});

  final TextEditingController controller;
  final String label;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final String? helperText;
  final String? Function(int fils)? check;
  final bool allowAnyBalance;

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
    // A number with blanks in it also shows how it reads: 120 450 may be a
    // missed operator.
    if (expr || text.trim().contains(RegExp(r'\s'))) {
      final r = expr ? evaluateExpression(text) : null;
      final fils = expr ? r!.fils : parseAmount(text);
      if (fils != null) {
        final result = amountToInput(fils);
        // Nothing to add to a plain negative number.
        if (!expr || result != latinDigits(text)) {
          helper = '= $result';
          helperStyle = const TextStyle(color: Color(0xFF0E7A5F), fontWeight: FontWeight.w600);
        }
      } else {
        helper = r?.error == ExprError.divideByZero ? l.divideByZero : l.expressionInvalid;
        helperStyle = const TextStyle(color: Color(0xFFB3261E));
      }
    }
    return TextFormField(
      controller: widget.controller,
      autofocus: widget.autofocus,
      onFieldSubmitted: widget.onSubmitted,
      keyboardType: TextInputType.numberWithOptions(decimal: true, signed: widget.allowAnyBalance),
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
          helperMaxLines: 3,
          errorMaxLines: 2),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return widget.allowAnyBalance ? null : l.enterAmount;
        final expr = isExpression(v);
        final r = expr ? evaluateExpression(v) : null;
        final fils = expr ? r!.fils : parseAmount(v);
        if (fils == null) {
          return expr ? (r!.error == ExprError.divideByZero ? l.divideByZero : l.expressionInvalid) : (widget.allowAnyBalance ? l.enterAmount : l.enterPositiveAmount(appCurrency.decimals));
        }
        if (fils <= 0 && !widget.allowAnyBalance) return l.enterPositiveAmount(appCurrency.decimals);
        return widget.check?.call(fils);
      },
    );
  }
}
