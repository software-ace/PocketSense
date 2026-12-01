import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/screens/budgets_screen.dart';

import 'helpers/localized_app.dart';
import 'helpers/screen_with_db.dart';

/// A phone's width in the test font, whose square glyphs run wider than real
/// ones: hence a lower pixel ratio than pumpScreenWithDb's.
Future<void> pumpBudgetsOnPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(localizedApp(const BudgetsScreen()));
  await settleWithDb(tester);
}

void main() {
  setUp(useSeededTestDb);
  final repo = FinanceRepo();

  Future<int> groceriesId() async => (await repo.categories()).firstWhere((c) => c.name == 'Groceries').id;

  testWidgets('a budget overspent fourfold says 400%, not the bar\'s cap', (tester) async {
    await tester.runAsync(() async {
      final groceries = await groceriesId();
      await repo.insertBudget(categoryIds: [groceries], limitFils: 100000);
      await repo.insertTransaction(amountFils: 400000, type: 'expense', date: DateTime.now(), description: 'x', categoryId: groceries);
    });
    await pumpBudgetsOnPhone(tester);
    expect(find.text('400%'), findsOneWidget);
  });

  group('on a phone, a budget can be deleted', () {
    Future<void> pumpWithBudget(WidgetTester tester) async {
      await tester.runAsync(() async => repo.insertBudget(categoryIds: [await groceriesId()], limitFils: 100000));
      await pumpBudgetsOnPhone(tester);
    }

    Future<void> confirmAndExpectGone(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await settleWithDb(tester);
      expect(await tester.runAsync(repo.budgetProgress), isEmpty);
      expect(find.text('Groceries'), findsNothing);
      await settleWithDb(tester); // the reload after the delete
    }

    testWidgets('by swiping its card, after Cancel kept it', (tester) async {
      await pumpWithBudget(tester);
      await tester.drag(find.text('Groceries'), const Offset(-600, 0));
      await settleWithDb(tester);
      await tester.tap(find.text('Cancel'));
      await settleWithDb(tester);
      expect(await tester.runAsync(repo.budgetProgress), hasLength(1), reason: 'Cancel must not delete');
      expect(find.text('Groceries'), findsOneWidget);

      await tester.drag(find.text('Groceries'), const Offset(-600, 0));
      await settleWithDb(tester);
      await confirmAndExpectGone(tester);
    });

    testWidgets('from its edit dialog', (tester) async {
      await pumpWithBudget(tester);
      await tester.tap(find.text('Groceries'));
      await settleWithDb(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await settleWithDb(tester);
      await confirmAndExpectGone(tester);
    });
  });

  group('editor (#33)', () {
    Future<void> openNew(WidgetTester tester) async {
      await pumpBudgetsOnPhone(tester);
      await tester.tap(find.text('New'));
      await settleWithDb(tester);
      await tester.enterText(find.byType(TextField).at(1), '500');
      // Focused, it would scroll itself back into view after each scroll.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text('Save'));
      await settleWithDb(tester);
    }

    Future<void> tick(WidgetTester tester, String name) async {
      final tile = find.widgetWithText(CheckboxListTile, name);
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      final before = tester.widget<CheckboxListTile>(tile).value;
      await tester.tap(tile);
      await tester.pump();
      expect(tester.widget<CheckboxListTile>(tile).value, isNot(before), reason: 'tapping $name');
    }

    testWidgets('All categories ticks every expense category there is now, and that list is saved', (tester) async {
      await openNew(tester);
      await tester.tap(find.text('All categories'));
      await tester.pump();
      await save(tester);
      final expense = [for (final c in await tester.runAsync(repo.categories) ?? []) if (c.type == 'expense') c.id];
      final saved = (await tester.runAsync(repo.budgets))!.single;
      expect(saved.categoryIds.toSet(), expense.toSet());
      // Labelled by the first two, then how many more.
      expect(find.textContaining(RegExp(r'^\w[^,]*, [^+]+ \+\d+$')), findsOneWidget);
    });

    testWidgets('ticking a parent ticks its subcategories, and one can be unticked', (tester) async {
      await openNew(tester);
      await tick(tester, 'Transport');
      await tick(tester, 'Taxi');
      await tester.enterText(find.byType(TextField).first, 'Getting about');
      FocusManager.instance.primaryFocus?.unfocus();
      await save(tester);
      final saved = (await tester.runAsync(repo.budgets))!.single;
      expect(saved.name, 'Getting about');
      expect(saved.categoryNames, ['Transport', 'Car Maintenance', 'Fuel', 'Parking']);
      expect(find.text('Getting about'), findsOneWidget);
    });

    testWidgets('editing keeps what was ticked', (tester) async {
      await tester.runAsync(() async {
        final cats = await repo.categories();
        int id(String n) => cats.firstWhere((c) => c.name == n).id;
        await repo.insertBudget(categoryIds: [id('Groceries'), id('Rent')], limitFils: 100000);
      });
      await pumpBudgetsOnPhone(tester);
      expect(find.text('Groceries, Rent'), findsOneWidget);
      await tester.tap(find.text('Groceries, Rent'));
      await settleWithDb(tester);
      await tick(tester, 'Groceries');
      await save(tester);
      expect((await tester.runAsync(repo.budgets))!.single.categoryNames, ['Rent']);
    });

    // Changed on a paired device, where nothing stops it.
    testWidgets('a budget whose only category became income asks for one, instead of failing to save', (tester) async {
      await tester.runAsync(() async {
        final groceries = await groceriesId();
        await repo.insertBudget(categoryIds: [groceries], limitFils: 100000);
        await (await LocalStore.instance()).updateRow('categories', groceries, {'type': 'income'});
      });
      await pumpBudgetsOnPhone(tester);
      await tester.tap(find.text('Groceries'));
      await settleWithDb(tester);
      await save(tester);
      expect(find.text('Choose at least one category'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
