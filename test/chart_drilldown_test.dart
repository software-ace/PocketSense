import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/screens/dashboard_screen.dart';

import 'helpers/localized_app.dart';
import 'helpers/screen_with_db.dart';

// #37: a Home pie's slice opens the entries behind it, largest first.
void main() {
  setUp(useSeededTestDb);
  final repo = FinanceRepo();
  final today = DateTime.now();

  Future<int> cat(String name) async => (await repo.categories()).firstWhere((c) => c.name == name).id;
  Future<void> spend(WidgetTester tester, List<(int fils, String category, String description, String? merchant)> entries, {String type = 'expense'}) =>
      tester.runAsync(() async {
        for (final (fils, category, description, merchant) in entries) {
          await repo.insertTransaction(amountFils: fils, type: type, date: today, description: description, merchant: merchant, categoryId: await cat(category));
        }
      });

  // After a change both Home and the sheet reload, each a chain of queries.
  Future<void> settleReloads(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await settleWithDb(tester);
    }
  }

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(localizedApp(const DashboardScreen()));
    await settleWithDb(tester);
  }

  // The legend row of [label] in the card titled [card].
  Future<void> openRow(WidgetTester tester, String card, String label) async {
    await tester.scrollUntilVisible(find.text(card), 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final row = find.descendant(of: find.ancestor(of: find.text(card), matching: find.byType(Card)), matching: find.widgetWithText(InkWell, label));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await settleWithDb(tester);
  }

  final sheet = find.byType(DraggableScrollableSheet);
  Finder inSheet(Finder f) => find.descendant(of: sheet, matching: f);
  List<String> titles(WidgetTester tester) => [
        for (final t in tester.widgetList<ListTile>(inSheet(find.byType(ListTile)))) ((t.title as Text).data!),
      ];

  testWidgets("a category's row opens its entries, largest first, with its subcategories as chips", (tester) async {
    await spend(tester, [(5000, 'Taxi', 'Ride', null), (30000, 'Fuel', 'Fill-up', 'Total'), (8000, 'Transport', 'Bus', null), (2000, 'Groceries', 'Milk', null)]);
    await pumpHome(tester);
    await openRow(tester, 'By Category', 'Transport');

    expect(titles(tester), ['Fill-up', 'Bus', 'Ride']);
    expect(inSheet(find.textContaining('3 entries')), findsOneWidget);
    expect(inSheet(find.textContaining('96% of ')), findsOneWidget, reason: '43 of the 45 spent this month');
    expect(inSheet(find.widgetWithText(ChoiceChip, 'Transport, no subcategory  JOD 8.000')), findsOneWidget);

    await tester.tap(inSheet(find.widgetWithText(ChoiceChip, 'Fuel  JOD 30.000')));
    await tester.pumpAndSettle();
    expect(titles(tester), ['Fill-up']);
    expect(inSheet(find.textContaining('1 entry')), findsOneWidget);
  });

  testWidgets('without entries filed under the parent itself, there is no chip for them', (tester) async {
    await spend(tester, [(5000, 'Taxi', 'Ride', null), (30000, 'Fuel', 'Fill-up', null)]);
    await pumpHome(tester);
    await openRow(tester, 'By Category', 'Transport');
    expect(inSheet(find.byType(ChoiceChip)), findsNWidgets(3), reason: 'All, Fuel, Taxi');
    expect(inSheet(find.textContaining('no subcategory')), findsNothing);
  });

  testWidgets('past six slices, "+N more" lists every one; a slice opened from it goes back to it', (tester) async {
    await spend(tester, [
      for (final (i, c) in ['Groceries', 'Dining Out', 'Coffee', 'Transport', 'Housing', 'Utilities', 'Health'].indexed) ((10 - i) * 1000, c, c, null),
    ]);
    await pumpHome(tester);
    expect(find.text('Health'), findsNothing, reason: 'the smallest, past the five rows');
    await openRow(tester, 'By Category', '+2 more');

    expect(titles(tester), ['Groceries', 'Dining Out', 'Coffee', 'Transport', 'Housing', 'Utilities', 'Health']);
    await tester.tap(inSheet(find.text('Health')));
    await settleWithDb(tester);
    expect(inSheet(find.textContaining('1 entry')), findsOneWidget);
    await tester.tap(inSheet(find.byType(BackButton)));
    await settleWithDb(tester);
    expect(titles(tester), hasLength(7));
  });

  testWidgets('"Other" merchants has no chips; one merchant has its categories', (tester) async {
    await spend(tester, [
      (9000, 'Groceries', 'Shop', 'A'), (1000, 'Coffee', 'Latte', 'A'),
      for (final (fils, m) in [(700, 'B'), (650, 'C'), (600, 'D'), (550, 'E'), (300, 'F'), (200, 'G')]) (fils, 'Coffee', 'x $m', m),
    ]);
    await pumpHome(tester);
    await openRow(tester, 'By Merchant', 'Other');
    expect(titles(tester), unorderedEquals(['x F', 'x G']));
    expect(inSheet(find.byType(ChoiceChip)), findsNothing);
    await tester.tapAt(const Offset(10, 10)); // outside the sheet
    await settleWithDb(tester);

    await openRow(tester, 'By Merchant', 'A');
    expect(titles(tester), ['Shop', 'Latte']);
    expect(inSheet(find.byType(ChoiceChip)), findsNWidgets(3), reason: 'All, Groceries, Coffee');
  });

  testWidgets('Income opens the income entries', (tester) async {
    await spend(tester, [(2000, 'Groceries', 'Milk', null)]);
    await spend(tester, [(900000, 'Salary', 'Pay', null), (50000, 'Freelance', 'Logo', null)], type: 'income');
    await pumpHome(tester);
    await openRow(tester, 'Monthly Income vs Spending', 'Income: JOD 950.000');
    expect(titles(tester), ['Pay', 'Logo']);
  });

  testWidgets('swiping an entry away asks first, as in Activity', (tester) async {
    await spend(tester, [(30000, 'Fuel', 'Fill-up', null), (5000, 'Taxi', 'Ride', null)]);
    await pumpHome(tester);
    await openRow(tester, 'By Category', 'Transport');

    await tester.drag(inSheet(find.text('Ride')), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await settleWithDb(tester);
    expect(titles(tester), ['Fill-up', 'Ride']);

    await tester.drag(inSheet(find.text('Ride')), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settleReloads(tester);
    expect(titles(tester), ['Fill-up']);
    expect((await tester.runAsync(repo.transactions))!.map((t) => t.description), ['Fill-up']);
  });

  testWidgets('an edit that moves an entry to another category says where it went', (tester) async {
    await spend(tester, [(30000, 'Fuel', 'Fill-up', null), (5000, 'Taxi', 'Ride', null)]);
    await pumpHome(tester);
    await openRow(tester, 'By Category', 'Transport');

    await tester.tap(inSheet(find.text('Ride')));
    await settleWithDb(tester);
    await tester.tap(find.byType(DropdownButtonFormField<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Groceries').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await settleReloads(tester);

    expect(find.text('Moved to Groceries'), findsOneWidget);
    expect(titles(tester), ['Fill-up']);
  });

  testWidgets('a slice whose last entry is deleted closes its sheet', (tester) async {
    await spend(tester, [(5000, 'Taxi', 'Ride', null), (2000, 'Groceries', 'Milk', null)]);
    await pumpHome(tester);
    await openRow(tester, 'By Category', 'Transport');
    await tester.drag(inSheet(find.text('Ride')), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await settleReloads(tester);
    expect(sheet, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('in Arabic, "+6" stays one left-to-right run, so the plus stays before the number', (tester) async {
    await spend(tester, [
      for (final (i, c) in ['Groceries', 'Dining Out', 'Coffee', 'Transport', 'Housing', 'Utilities', 'Health'].indexed) ((10 - i) * 1000, c, c, null),
    ]);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(localizedApp(const DashboardScreen(), locale: const Locale('ar')));
    await settleWithDb(tester);
    expect(find.text('\u2066+2\u2069 أخرى'), findsOneWidget);
  });
}
