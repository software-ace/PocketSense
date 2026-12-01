import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/screens/transactions_screen.dart';

import 'helpers/localized_app.dart';
import 'helpers/screen_with_db.dart';

// #38: Activity by day, with each day's spending, and a Date filter.
void main() {
  setUp(useSeededTestDb);
  final repo = FinanceRepo();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  Future<int> cat(String name) async => (await repo.categories()).firstWhere((c) => c.name == name).id;
  Future<void> add(WidgetTester tester, List<(DateTime day, int fils, String description, {String type, String? merchant, String category})> entries) =>
      tester.runAsync(() async {
        for (final e in entries) {
          await repo.insertTransaction(
              amountFils: e.$2, type: e.type, date: e.$1, description: e.$3, merchant: e.merchant, categoryId: await cat(e.category));
        }
      });
  (DateTime, int, String, {String type, String? merchant, String category}) spend(DateTime day, int fils, String description,
          {String type = 'expense', String? merchant, String category = 'Groceries'}) =>
      (day, fils, description, type: type, merchant: merchant, category: category);

  Future<void> pumpDesktop(WidgetTester tester) async {
    tester.view.physicalSize = const Size(2800, 1800);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(localizedApp(const TransactionsScreen()));
    await settleWithDb(tester);
  }

  double top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

  test("a day's total counts every match that day, with the same filters as the list", () async {
    final store = await LocalStore.openInMemoryForTest(seed: true);
    LocalStore.overrideInstanceForTest(store);
    final coffee = await cat('Coffee');
    final day = DateTime(2026, 11, 10);
    await repo.insertTransaction(amountFils: 1500, type: 'expense', date: day, description: 'Latte', categoryId: coffee);
    await repo.insertTransaction(amountFils: 2500, type: 'expense', date: day, description: 'Lunch', categoryId: await cat('Groceries'));
    await repo.insertTransaction(amountFils: 9000, type: 'income', date: day, description: 'Pay');
    await repo.insertTransaction(amountFils: 700, type: 'expense', date: DateTime(2026, 11, 9), description: 'Flat white', categoryId: coffee);

    expect(await repo.dailyTotals(type: 'expense'), {day: 4000, DateTime(2026, 11, 9): 700});
    expect(await repo.dailyTotals(type: 'expense', categoryId: coffee, from: day, to: day), {day: 1500});
    expect(await repo.dailyTotals(type: 'income'), {day: 9000});
    expect(await repo.dailyTotals(type: 'expense', q: 'latte'), {day: 1500});
  });

  testWidgets('on a phone, entries sit under their day, which shows what was spent; rows name category and merchant', (tester) async {
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    await add(tester, [
      spend(today, 2500, 'Lunch', merchant: 'Reem', category: 'Dining Out'),
      spend(today, 1500, 'Latte', category: 'Coffee'),
      spend(today, 900000, 'Pay', type: 'income', category: 'Salary'),
      spend(yesterday, 700, 'Bread'),
    ]);
    await pumpScreenWithDb(tester, const TransactionsScreen());

    final todayName = DateFormat.MMMEd().format(today), yesterdayName = DateFormat.MMMEd().format(yesterday);
    expect(find.text('Spent JOD 4.000'), findsOneWidget, reason: 'spending only: not the pay');
    expect(find.text('Spent JOD 0.700'), findsOneWidget);
    expect(top(tester, todayName) < top(tester, 'Lunch'), isTrue);
    expect(top(tester, 'Latte') < top(tester, yesterdayName), isTrue);
    expect(top(tester, yesterdayName) < top(tester, 'Bread'), isTrue);
    expect(find.text('Dining Out · Reem'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget, reason: 'no merchant, no dot');

    await tester.tap(find.text('Income'));
    await settleWithDb(tester);
    expect(find.text('Received JOD 900.000'), findsOneWidget);
    expect(find.textContaining('Spent'), findsNothing);
    expect(find.text(yesterdayName), findsNothing, reason: 'no income that day');
  });

  testWidgets("a day cut off by the page still shows all of its spending", (tester) async {
    await tester.runAsync(() async {
      final store = await LocalStore.instance();
      await store.write((txn) async {
        for (var i = 0; i < 201; i++) {
          await store.insertIn(txn, 'transactions', {'amount_fils': 100, 'type': 'expense', 'date': '2026-01-05', 'description': 'e$i'});
        }
      });
    });
    await pumpScreenWithDb(tester, const TransactionsScreen());
    expect(find.text('Spent JOD 20.100'), findsOneWidget, reason: '201 entries, 200 of them shown');
  });

  testWidgets('the Date chip keeps the days picked; its ✕ brings back the rest', (tester) async {
    final lastMonth = DateTime(now.year, now.month - 1, 15);
    await add(tester, [spend(today, 1000, 'Now'), spend(lastMonth, 2000, 'Then'), spend(DateTime(now.year, now.month - 3, 15), 3000, 'Long ago')]);
    await pumpScreenWithDb(tester, const TransactionsScreen());

    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last month'));
    await settleWithDb(tester);

    expect(find.text('Then'), findsOneWidget);
    expect(find.text('Now'), findsNothing);
    expect(find.text('Long ago'), findsNothing);
    final chip = find.widgetWithText(InputChip, DateFormat.yMMMM().format(lastMonth));
    expect(chip, findsOneWidget, reason: 'the chip names the month');

    await tester.tap(find.descendant(of: chip, matching: find.byIcon(Icons.clear)));
    await settleWithDb(tester);
    expect(['Now', 'Then', 'Long ago'].map((d) => find.text(d).evaluate().length), [1, 1, 1]);
  });

  testWidgets('on the desktop, the table has a row per day, and the Date chip opens a menu; Custom range takes typed dates', (tester) async {
    await add(tester, [
      spend(DateTime(now.year, 1, 15), 1000, 'Inside', merchant: 'Reem'),
      spend(DateTime(now.year, 1, 25), 2000, 'Outside'),
    ]);
    await pumpDesktop(tester);
    expect(find.text(DateFormat.yMMMMEEEEd().format(DateTime(now.year, 1, 15))), findsOneWidget);
    expect(find.text('Spent JOD 1.000'), findsOneWidget);
    expect(find.text('Date'), findsOneWidget, reason: 'the chip, not a column');

    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckedPopupMenuItem<String>), findsNWidgets(7));
    await tester.tap(find.text('Custom range…'));
    await tester.pumpAndSettle();
    final fields = find.descendant(of: find.byType(Dialog), matching: find.byType(TextField));
    final fmt = DateFormat.yMd();
    await tester.enterText(fields.at(0), fmt.format(DateTime(now.year, 1, 10)));
    await tester.enterText(fields.at(1), fmt.format(DateTime(now.year, 1, 20)));
    await tester.tap(find.text('OK'));
    await settleWithDb(tester);

    expect(find.text('Inside'), findsOneWidget);
    expect(find.text('Outside'), findsNothing);
    expect(find.widgetWithText(InputChip, 'Jan 10 – Jan 20'), findsOneWidget);
  });

  testWidgets('Today, and Last 7 days with today as the 7th', (tester) async {
    DateTime daysAgo(int n) => DateTime(today.year, today.month, today.day - n);
    await add(tester, [spend(today, 1000, 'Now'), spend(daysAgo(6), 2000, 'Sixth day back'), spend(daysAgo(7), 3000, 'Eighth day')]);
    await pumpScreenWithDb(tester, const TransactionsScreen());

    Future<void> pick(String option) async {
      await tester.tap(find.ancestor(of: find.byIcon(Icons.calendar_month_outlined), matching: find.byWidgetPredicate((w) => w is ActionChip || w is InputChip)));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(ListTile), matching: find.text(option)));
      await settleWithDb(tester);
    }

    await pick('Last 7 days');
    expect(find.widgetWithText(InputChip, 'Last 7 days'), findsOneWidget);
    expect(['Now', 'Sixth day back', 'Eighth day'].map((d) => find.text(d).evaluate().length), [1, 1, 0]);

    await pick('Today');
    expect(find.widgetWithText(InputChip, 'Today'), findsOneWidget);
    expect(['Now', 'Sixth day back', 'Eighth day'].map((d) => find.text(d).evaluate().length), [1, 0, 0]);
  });

  testWidgets('a preset moves on with the clock: "Today" picked before midnight is the new day after it', (tester) async {
    var clock = DateTime(2026, 11, 30, 23, 50);
    TransactionsScreen.now = () => clock;
    addTearDown(() => TransactionsScreen.now = DateTime.now);
    await add(tester, [spend(DateTime(2026, 11, 30), 1000, 'Late snack')]);
    await pumpScreenWithDb(tester, const TransactionsScreen());
    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(ListTile), matching: find.text('Today')));
    await settleWithDb(tester);
    expect(find.text('Late snack'), findsOneWidget);

    clock = DateTime(2026, 12, 1, 0, 10);
    await add(tester, [spend(DateTime(2026, 12, 1), 2000, 'Breakfast')]); // a change reloads the list
    await settleWithDb(tester);
    expect(find.text('Breakfast'), findsOneWidget);
    expect(find.text('Late snack'), findsNothing);
    expect(find.widgetWithText(InputChip, 'Today'), findsOneWidget);
  });
}
