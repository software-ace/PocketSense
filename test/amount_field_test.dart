import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/settings/manage_accounts_screen.dart';
import 'package:pocket_sense/utils/format.dart';
import 'package:pocket_sense/widgets/amount_field.dart';

import 'helpers/localized_app.dart';
import 'helpers/screen_with_db.dart';

void main() {
  group('AmountField', () {
    final form = GlobalKey<FormState>();

    Future<void> type(WidgetTester tester, String text) async {
      final ctrl = TextEditingController();
      addTearDown(ctrl.dispose);
      await tester.pumpWidget(localizedApp(Scaffold(body: Form(key: form, child: AmountField(controller: ctrl, label: 'Amount')))));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), text);
      await tester.pumpAndSettle();
    }

    testWidgets('previews a negative result with its real value', (tester) async {
      await type(tester, '1 - 6.3');
      expect(find.text('= -5.3'), findsOneWidget);
      await type(tester, '1 - 1.3');
      expect(find.text('= -0.3'), findsOneWidget);
      expect(form.currentState!.validate(), isFalse);
    });

    testWidgets("previews the result in the currency's decimals", (tester) async {
      addTearDown(() => appCurrency = currencies.first);
      appCurrency = Currency.byCode('USD')!;
      await type(tester, '10 / 3');
      expect(find.text('= 3.33'), findsOneWidget);
    });

    testWidgets('rejects two numbers missing an operator', (tester) async {
      await type(tester, '120 45');
      expect(find.text('Invalid expression.'), findsOneWidget);
      expect(form.currentState!.validate(), isFalse);
    });

    testWidgets('shows how spaced thousands read', (tester) async {
      await type(tester, '120 450');
      expect(find.text('= 120450'), findsOneWidget);
      expect(form.currentState!.validate(), isTrue);
    });
  });

  group('opening balance', () {
    setUp(useSeededTestDb);
    final opening = find.widgetWithText(TextFormField, 'Opening balance');

    Future<void> openForm(WidgetTester tester) async {
      await pumpScreenWithDb(tester, const ManageAccountsScreen());
      await tester.tap(find.text('New account'));
      await settleWithDb(tester);
      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Visa');
    }

    Future<void> save(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await settleWithDb(tester);
    }

    Future<int?> saved(WidgetTester tester) async =>
        (await tester.runAsync(() => FinanceRepo().accounts()))!.where((a) => a.name == 'Visa').firstOrNull?.openingFils;

    testWidgets('previews an expression and saves its result', (tester) async {
      await openForm(tester);
      await tester.enterText(opening, '1000 - 250 * 2');
      await tester.pumpAndSettle();
      expect(find.text('= 500'), findsOneWidget);
      await save(tester);
      expect(await saved(tester), 500000);
    });

    testWidgets('says what is wrong with an expression', (tester) async {
      await openForm(tester);
      await tester.enterText(opening, '10 / 0');
      await save(tester);
      expect(find.text('Cannot divide by zero.'), findsOneWidget);
      expect(find.text('Enter an amount'), findsNothing);
      expect(await saved(tester), isNull);
    });

    testWidgets('still takes a negative balance, keeping the hint', (tester) async {
      await openForm(tester);
      await tester.enterText(opening, '-120');
      await tester.pumpAndSettle();
      expect(find.textContaining('start with a minus'), findsOneWidget);
      await save(tester);
      expect(await saved(tester), -120000);
    });

    testWidgets('still takes an empty balance as zero', (tester) async {
      await openForm(tester);
      await save(tester);
      expect(await saved(tester), 0);
    });
  });
}
