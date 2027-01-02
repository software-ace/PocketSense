import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/utils/format.dart';
import 'package:pocket_sense/utils/math_expr.dart';

void main() {
  group('evaluateExpression', () {
    test('adds, subtracts, multiplies and divides', () {
      expect(evaluateExpression('120 + 45 + 300').fils, 465000);
      expect(evaluateExpression('10 - 4').fils, 6000);
      expect(evaluateExpression('2.5 * 4').fils, 10000);
      expect(evaluateExpression('10 / 4').fils, 2500);
    });

    test('keeps standard precedence and parentheses', () {
      expect(evaluateExpression('2 + 3 * 4').fils, 14000);
      expect(evaluateExpression('(2 + 3) * 4').fils, 20000);
      expect(evaluateExpression('10 / 2 / 5').fils, 1000);
    });

    test('rounds to fils', () {
      expect(evaluateExpression('10 / 3').fils, 3333);
      expect(evaluateExpression('1 / 3').fils, 333);
    });

    test("rounds to the currency's decimals, so the saved amount can be edited", () {
      addTearDown(() => appCurrency = currencies.first);
      appCurrency = Currency.byCode('USD')!;
      expect(evaluateExpression('10 / 3').fils, 3330);
      expect(evaluateExpression('20 / 3').fils, 6670);
      expect(evaluateExpression('-20 / 3').fils, -6670);
      expect(parseAmount(amountToInput(evaluateExpression('10 / 3').fils!)), 3330);
      appCurrency = Currency.byCode('JPY')!;
      expect(evaluateExpression('10 / 3').fils, 3000);
      expect(evaluateExpression('1,500 * 2').fils, 3000000);
    });

    test('takes a blank inside a number only between thousands', () {
      expect(evaluateExpression('1 250 + 50').fils, 1300000);
      expect(evaluateExpression('120 45 + 5').error, ExprError.invalid);
      expect(evaluateExpression('5 + 1.5 250').error, ExprError.invalid);
    });

    test('accepts the app\u0027s digits and separators', () {
      expect(evaluateExpression('١٢٠ + ٤٥').fils, 165000);
      expect(evaluateExpression('1,200 + 800').fils, 2000000);
      expect(evaluateExpression('12.5 × 2').fils, 25000);
      expect(evaluateExpression('10 ÷ 4').fils, 2500);
    });

    test('allows unary minus and spaces', () {
      expect(evaluateExpression('-5 + 10').fils, 5000);
      expect(evaluateExpression('  120+45  ').fils, 165000);
    });

    test('reports division by zero', () {
      expect(evaluateExpression('10 / 0').error, ExprError.divideByZero);
      expect(evaluateExpression('5 / (3 - 3)').error, ExprError.divideByZero);
    });

    test('reports invalid input', () {
      expect(evaluateExpression('10 +').error, ExprError.invalid);
      expect(evaluateExpression('(10 + 5').error, ExprError.invalid);
      expect(evaluateExpression('10 + abc').error, ExprError.invalid);
      expect(evaluateExpression('12,5 + 1').error, ExprError.invalid);
      expect(evaluateExpression('').error, ExprError.invalid);
    });

    test('rejects a result too big to be money', () {
      expect(evaluateExpression('99999999999999 * 99999').error, ExprError.invalid);
      expect(evaluateExpression('999999999999 * 999999999999').error, ExprError.invalid);
      expect(evaluateExpression('999999999999999999999999999999').error, ExprError.invalid);
    });

    test('rejects an expression too long to be real', () {
      expect(evaluateExpression('1 +' * 200).error, ExprError.invalid);
    });
  });

  group('isExpression', () {
    test('detects operators and parentheses, not plain numbers', () {
      expect(isExpression('120 + 45'), isTrue);
      expect(isExpression('(10)'), isTrue);
      expect(isExpression('12.5'), isFalse);
      expect(isExpression('1,200'), isFalse);
    });
  });

  group('filsFromInput', () {
    test('reads a plain number with parseAmount rules first', () {
      expect(filsFromInput('12.5'), 12500);
      expect(filsFromInput('١٢٠'), 120000);
      expect(filsFromInput('abc'), isNull);
    });

    test('falls back to the expression evaluator', () {
      expect(filsFromInput('120 + 45 + 300'), 465000);
      expect(filsFromInput('10 / 0'), isNull);
    });

    test('never throws, even on a number too long for int.parse', () {
      expect(filsFromInput('9' * 25), isNull);
      expect(filsFromInput('${'9' * 15}.${'9' * 15}'), isNull);
    });
  });
}
