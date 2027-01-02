import 'dart:math' show pow;

import 'format.dart';

/// Why an expression in an amount field did not evaluate.
enum ExprError { invalid, divideByZero }

/// The outcome of evaluating what someone typed: a result in fils, or why
/// there is none.
class ExprResult {
  const ExprResult.ok(this.fils) : error = null;
  const ExprResult.err(this.error) : fils = null;

  final int? fils;
  final ExprError? error;
}

final _operator = RegExp(r'[+\-*/×÷()−]');

/// True when the text reads as an expression rather than a plain number:
/// it carries an operator or a parenthesis anywhere in it.
bool isExpression(String input) => _operator.hasMatch(input.trim());

/// Recursive-descent parser over the normalized text, in dinars.
class _Parser {
  _Parser(this.s);
  final String s;
  var i = 0;

  Never _bad() => throw ExprError.invalid;

  double number() {
    if (i < s.length && s[i] == '(') {
      i++;
      final v = expr();
      if (i >= s.length || s[i] != ')') _bad();
      i++;
      return v;
    }
    if (i < s.length && s[i] == '-') {
      i++;
      return -number();
    }
    final start = i;
    while (i < s.length && RegExp(r'[0-9.,]').hasMatch(s[i])) {
      i++;
    }
    if (start == i) _bad();
    var token = s.substring(start, i);
    // A thousands separator follows a digit and comes before exactly three,
    // the same rule [parseAmount] applies to a plain amount.
    if (token.contains(RegExp(r'(?<!\d),|,(?!\d{3}(?:[,.]|$))'))) _bad();
    token = token.replaceAll(',', '');
    final v = double.tryParse(token);
    if (v == null) _bad();
    return v;
  }

  double term() {
    var v = number();
    for (;;) {
      if (i < s.length && s[i] == '*') {
        i++;
        v *= number();
      } else if (i < s.length && s[i] == '/') {
        i++;
        final d = number();
        if (d == 0) throw ExprError.divideByZero;
        v /= d;
      } else {
        return v;
      }
    }
  }

  double expr() {
    var v = term();
    for (;;) {
      if (i < s.length && s[i] == '+') {
        i++;
        v += term();
      } else if (i < s.length && s[i] == '-') {
        i++;
        v -= term();
      } else {
        return v;
      }
    }
  }
}

/// Evaluates an arithmetic expression typed in an amount field, such as
/// `120 + 45 + 300`, and returns the result in fils. Accepts the same digits
/// and separators as [parseAmount] (via [latinDigits]), `× ÷ −` and
/// `* / -` alike, parentheses, and unary minus. Standard precedence:
/// multiplication and division before addition and subtraction. Numbers
/// keep [parseAmount]'s rule for commas: thousands groups only, so `12,5`
/// is not read as 125, and likewise for blanks. The result is rounded to the
/// currency's decimals: what is saved is what is shown, and can be edited.
ExprResult evaluateExpression(String input) {
  if (hasLooseBlank(input)) return const ExprResult.err(ExprError.invalid);
  final s = latinDigits(input).replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
  if (s.trim().isEmpty) return const ExprResult.err(ExprError.invalid);
  // A length cap: it bounds the parser's recursion, so a huge paste cannot
  // overflow the stack, and no real amount expression is this long.
  if (s.length > 200) return const ExprResult.err(ExprError.invalid);
  final p = _Parser(s);
  try {
    final v = p.expr();
    if (p.i < s.length) return const ExprResult.err(ExprError.invalid);
    // A cap no typo can mean: a double past this clamps to a huge int, which
    // would save absurd money without ever failing.
    if (!v.isFinite || v.abs() > 1e12) return const ExprResult.err(ExprError.invalid);
    final units = pow(10, appCurrency.decimals).toInt();
    return ExprResult.ok((v * units).round() * (filsPerDinar ~/ units));
  } on ExprError catch (e) {
    return ExprResult.err(e);
  }
}

/// Reads an amount field the way it is saved: a plain number first
/// ([parseAmount]), then, when the text carries operators, as an
/// expression ([evaluateExpression]). Returns null when neither reads.
int? filsFromInput(String input) {
  final plain = parseAmount(input);
  if (plain != null) return plain;
  if (!isExpression(input)) return null;
  return evaluateExpression(input).fils;
}
