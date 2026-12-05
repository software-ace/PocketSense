import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_sense/data/backup.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/screens/budgets_screen.dart';
import 'package:pocket_sense/screens/dashboard_screen.dart';
import 'package:pocket_sense/sync/merge.dart';
import 'package:pocket_sense/utils/budget_period.dart';

import 'helpers/localized_app.dart';
import 'helpers/screen_with_db.dart';

// #43: each month is measured against the limit the budget had then.
void main() {
  group('limit history', () {
    final history = <LimitChange>[
      (to: DateTime(2026, 3), limitFils: null, period: 'monthly'),
      (to: DateTime(2026, 6), limitFils: 350000, period: 'monthly'),
    ];

    test('each month takes its stretch, and today\'s limit after the last', () {
      int? at(int y, int m) => monthlyLimitFor(history, 400000, 'monthly', DateTime(y, m, 17));
      expect([at(2026, 2), at(2026, 3), at(2026, 5), at(2026, 6), at(2027, 1)], [null, 350000, 350000, 400000, 400000]);
    });

    test('a weekly limit counts per day of the month, as entered elsewhere', () {
      expect(monthlyLimitFor(const [], 25000, 'weekly', DateTime(2026, 9)), 107143); // 25 × 30 ÷ 7
      expect(monthlyLimitFor(const [], 25000, 'weekly', DateTime(2026, 2)), 100000); // 28 days
      expect(limitSetFor(const [], 25000, 'weekly', DateTime(2026, 9)), (limitFils: 25000, period: 'weekly'));
    });

    test('a second change in the same month adds nothing', () {
      final june = recordLimitChange(const [], oldFils: 1, oldPeriod: 'monthly', now: DateTime(2026, 6, 3));
      expect(recordLimitChange(june, oldFils: 2, oldPeriod: 'weekly', now: DateTime(2026, 6, 28)), june);
      expect(recordLimitChange(june, oldFils: 2, oldPeriod: 'weekly', now: DateTime(2026, 7, 1)), hasLength(2));
    });

    test('round-trips, and anything else is refused', () {
      expect(parseLimitHistory(encodeLimitHistory(history)), history);
      expect(parseLimitHistory(null), isEmpty);
      for (final bad in [
        7,
        'nope',
        '{}',
        '[{"to":"2026-13","limit_fils":1,"period":"monthly"}]',
        '[{"to":"2026-06","limit_fils":"1","period":"monthly"}]',
        '[{"to":"2026-06","limit_fils":-1,"period":"monthly"}]',
        '[{"to":"2026-06","limit_fils":1,"period":"daily"}]',
        '[3]',
      ]) {
        expect(parseLimitHistory(bad), isNull, reason: '$bad');
      }
    });
  });

  group('budgets keep their past limits', () {
    final repo = FinanceRepo();
    late LocalStore store;
    late int food, coffee;

    Future<void> spend(int fils, int category, DateTime day) =>
        repo.insertTransaction(amountFils: fils, type: 'expense', date: day, description: 'x', categoryId: category);

    setUp(() async {
      store = await LocalStore.openInMemoryForTest();
      LocalStore.overrideInstanceForTest(store);
      food = await repo.insertCategory(name: 'Food', type: 'expense', color: '#22c55e');
      coffee = await repo.insertCategory(name: 'Coffee', type: 'expense', color: '#8b5cf6');
    });

    test('a new budget has no limit before its month; a change counts from its month on', () async {
      final id = await repo.insertBudget(categoryIds: [food], limitFils: 400000, now: DateTime(2026, 3, 9));
      await spend(500000, food, DateTime(2026, 2, 2));
      await spend(380000, food, DateTime(2026, 4, 2));
      await repo.updateBudget(id, categoryIds: [food], limitFils: 600000, period: 'monthly', now: DateTime(2026, 6, 5));
      await repo.updateBudget(id, categoryIds: [food], limitFils: 650000, period: 'monthly', now: DateTime(2026, 6, 20));
      // A rename keeps the history as it is.
      await repo.updateBudget(id, categoryIds: [food], limitFils: 650000, period: 'monthly', name: 'Eating', now: DateTime(2026, 8, 1));

      final months = await repo.budgetMonths(2026);
      expect([for (final m in months.take(7)) m.limitFils], [null, null, 400000, 400000, 400000, 650000, 650000]);
      expect((months[1].spentFils, months[3].spentFils), (500000, 380000));
    });

    test('all budgets: a month counts only the budgets that existed then', () async {
      final transport = await repo.insertCategory(name: 'Transport', type: 'expense', color: '#0ea5e9');
      await repo.insertBudget(categoryIds: [food], limitFils: 400000, now: DateTime(2026, 1, 1));
      await repo.insertBudget(categoryIds: [transport], limitFils: 200000, now: DateTime(2026, 3, 1));
      for (final m in [2, 3]) {
        await spend(350000, food, DateTime(2026, m, 10));
        await spend(200000, transport, DateTime(2026, m, 10));
      }
      final all = await repo.budgetMonths(2026);
      // February: Food alone, under its 400; not 550 against 400.
      expect((all[1].spentFils, all[1].limitFils), (350000, 400000));
      expect((all[2].spentFils, all[2].limitFils), (550000, 600000));
      // Before any budget, every budget's categories are shown, with no limit.
      await spend(1000, transport, DateTime(2025, 6, 1));
      final june = (await repo.budgetMonths(2025))[5];
      expect((june.spentFils, june.limitFils), (1000, null));
    });

    test('a budget from before 2.9 has today\'s limit in every month', () async {
      await store.insertRow('budgets', {'category_id': food, 'category_ids': '[$food]', 'limit_fils': 400000, 'period': 'monthly'});
      expect({for (final m in await repo.budgetMonths(2025)) m.limitFils}, {400000});
    });

    test('all budgets: limits add up, and a category in two budgets is spent once', () async {
      await repo.insertBudget(categoryIds: [food], limitFils: 400000, now: DateTime(2026, 1, 1));
      final both = await repo.insertBudget(categoryIds: [food, coffee], limitFils: 100000, period: 'weekly', now: DateTime(2026, 9, 1));
      await spend(50000, food, DateTime(2026, 9, 3));
      await spend(7000, coffee, DateTime(2026, 9, 4));
      final all = await repo.budgetMonths(2026);
      expect((all[7].limitFils, all[8].limitFils), (400000, 400000 + 428571)); // 100 a week × 30 ÷ 7
      expect(all[8].spentFils, 57000);
      expect((await repo.budgetMonths(2026, budgetId: both))[8].spentFils, 57000);
    });

    test('a backup keeps the history, and refuses a broken one', () async {
      final id = await repo.insertBudget(categoryIds: [food], limitFils: 400000, now: DateTime(2026, 3, 9));
      await repo.updateBudget(id, categoryIds: [food], limitFils: 600000, period: 'monthly', now: DateTime(2026, 6, 5));
      final json = await Backup.export(store);
      final fresh = await LocalStore.openInMemoryForTest();
      await Backup.import(fresh, json);
      expect((await fresh.db.query('budgets')).single['limit_history'], (await store.db.query('budgets')).single['limit_history']);

      final doc = jsonDecode(json) as Map<String, dynamic>;
      ((doc['tables'] as Map)['budgets'] as List).single['limit_history'] = '[{"to":"June"}]';
      await expectLater(Backup.import(fresh, jsonEncode(doc)),
          throwsA(isA<BackupException>().having((e) => e.problem, 'problem', BackupProblem.badData)));
    });
  });

  group('sync', () {
    late LocalStore a, b;
    late int budget;

    setUp(() async {
      a = await LocalStore.openInMemoryForTest();
      b = await LocalStore.openInMemoryForTest();
      final food = await a.insertRow('categories', {'name': 'Food', 'type': 'expense', 'color': '#22c55e'});
      budget = await a.insertRow('budgets', {
        'category_id': food,
        'category_ids': '[$food]',
        'limit_fils': 400000,
        'period': 'monthly',
        'limit_history': encodeLimitHistory([(to: DateTime(2026, 3), limitFils: null, period: 'monthly')]),
      });
      await Merge.apply(b, await Merge.changesSince(a, 0));
    });

    // What a device on 2.8 sends: no limit_history.
    Future<Map<String, Object?>> withoutHistory(LocalStore from, int since) async {
      final changes = await Merge.changesSince(from, since);
      for (final r in (changes['tables'] as Map)['budgets'] as List) {
        (r as Map).remove('limit_history');
      }
      return changes;
    }

    test('a limit changed on a 2.8 device is recorded where it arrives', () async {
      final since = (await Merge.changesSince(a, 0))['up_to'] as int;
      await a.updateRow('budgets', budget, {'limit_fils': 600000});
      await Merge.apply(b, await withoutHistory(a, since));

      final row = (await b.db.query('budgets')).single;
      final now = DateTime.now();
      expect(row['limit_fils'], 600000);
      expect(parseLimitHistory(row['limit_history']), [
        (to: DateTime(2026, 3), limitFils: null, period: 'monthly'),
        (to: DateTime(now.year, now.month), limitFils: 400000, period: 'monthly'),
      ]);
    });

    test('a broken history from a peer is refused before anything is written', () async {
      final since = (await Merge.changesSince(a, 0))['up_to'] as int;
      await a.updateRow('budgets', budget, {'limit_fils': 600000, 'limit_history': 'not json'});
      await expectLater(Merge.apply(b, await Merge.changesSince(a, since)), throwsA(isA<SyncDataException>()));
      expect((await b.db.query('budgets')).single['limit_fils'], 400000);
    });
  });

  group('screens', () {
    setUp(useSeededTestDb);
    final repo = FinanceRepo();
    Future<int> groceries() async => (await repo.categories()).firstWhere((c) => c.name == 'Groceries').id;

    // A 540-wide phone, as the Home and Budgets tests use: the test font's
    // square glyphs run wider than real ones.
    Future<void> pump(WidgetTester tester, Widget screen) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(localizedApp(screen));
      await settleWithDb(tester);
    }

    // The sheet's rows, not Home's or the Budgets tab's behind it.
    Finder inSheet(String text) => find.descendant(of: find.byType(DraggableScrollableSheet), matching: find.text(text));

    testWidgets('a budget card still edits on tap, and See entries lists what it counts', (tester) async {
      final now = DateTime.now();
      await tester.runAsync(() async {
        final g = await groceries();
        // Made three months ago at 100, raised to 150 earlier this month.
        final id = await repo.insertBudget(categoryIds: [g], limitFils: 100000, now: DateTime(now.year, now.month - 3, 1));
        await repo.updateBudget(id, categoryIds: [g], limitFils: 150000, period: 'monthly');
        await repo.insertTransaction(amountFils: 12000, type: 'expense', date: now, description: 'Bread', categoryId: g);
      });
      await pump(tester, const BudgetsScreen());
      await tester.tap(find.text('See entries'));
      await settleWithDb(tester);
      expect(inSheet('Bread'), findsOneWidget);
      expect(inSheet('of JOD\u00A0150.000'), findsOneWidget);
      Navigator.of(tester.element(find.text('Bread'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      expect(find.text('Edit budget'), findsOneWidget);
      // A new limit says what the months before keep: last month's 100,
      // not the 150 set earlier this month.
      expect(find.textContaining('Earlier months keep'), findsNothing);
      await tester.enterText(find.byType(TextField).at(1), '200');
      await tester.pump();
      expect(find.textContaining('Earlier months keep JOD\u00A0100.000 a month'), findsOneWidget);
    });

    testWidgets('a budget made this month has no earlier months to keep anything', (tester) async {
      await tester.runAsync(() async => repo.insertBudget(categoryIds: [await groceries()], limitFils: 100000));
      await pump(tester, const BudgetsScreen());
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(1), '200');
      await tester.pump();
      expect(find.textContaining('Earlier months keep'), findsNothing);
    });

    testWidgets('Home\'s Budget vs Spending: month numbers, the picked month\'s line, its entries', (tester) async {
      final now = DateTime.now();
      await tester.runAsync(() async {
        final g = await groceries();
        await repo.insertBudget(categoryIds: [g], limitFils: 100000);
        await repo.insertTransaction(amountFils: 130000, type: 'expense', date: now, description: 'Feast', categoryId: g);
      });
      await pump(tester, const DashboardScreen());
      await tester.scrollUntilVisible(find.text('Budget vs Spending'), 300, scrollable: find.byType(Scrollable).first);
      await tester.scrollUntilVisible(find.text('See entries'), 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();

      for (var m = 1; m <= 12; m++) {
        expect(find.text('$m'), findsWidgets);
      }
      expect(find.text('Over budget by JOD 30.000'), findsOneWidget);
      await tester.tap(find.text('See entries'));
      await settleWithDb(tester);
      expect(inSheet('Feast'), findsOneWidget);
      expect(inSheet('of JOD 100.000'), findsOneWidget);
    });

    testWidgets('in Arabic, the card lays out right to left without overflowing', (tester) async {
      await tester.runAsync(() async => repo.insertBudget(categoryIds: [await groceries()], limitFils: 25000, period: 'weekly'));
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(localizedApp(const DashboardScreen(), locale: const Locale('ar')));
      await settleWithDb(tester);
      await tester.scrollUntilVisible(find.text('عرض الحركات'), 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      // For all budgets, a line says weekly limits count per day; for one,
      // its own limit says how it was made.
      expect(find.text('السقوف الأسبوعية تُحتسب لكل يوم من الشهر.'), findsOneWidget);
      expect(find.textContaining('أسبوعيًا ×'), findsNothing);
      await tester.ensureVisible(find.byType(DropdownButton<int?>));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButton<int?>));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownMenuItem<int?>).last);
      await settleWithDb(tester);
      final days = DateTime(DateTime.now().year, DateTime.now().month + 1, 0).day;
      expect(find.text('\u206625.000\u2069\u00A0د.أ أسبوعيًا × $days يومًا'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
