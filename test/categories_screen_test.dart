import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/screens/categories_screen.dart';

import 'helpers/screen_with_db.dart';

void main() {
  setUp(useSeededTestDb);

  // Categories can come from a paired device or a backup with any text.
  testWidgets('a category with a colour that is not #rrggbb still lists', (tester) async {
    await tester.runAsync(() async =>
        (await LocalStore.instance()).insertRow('categories', {'name': 'Odd', 'type': 'expense', 'color': 'red'}));
    await pumpScreenWithDb(tester, const CategoriesScreen());
    expect(tester.takeException(), isNull);
    final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Odd'), 300, scrollable: list);
    expect(tester.takeException(), isNull, reason: 'its row builds');
    expect(find.text('Odd'), findsOneWidget);
  });

  testWidgets('a new subcategory is saved under its parent, of its type, and listed under it', (tester) async {
    await pumpScreenWithDb(tester, const CategoriesScreen());
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Tips');
    await tester.tap(find.byType(DropdownButtonFormField<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salary').last);
    await tester.pumpAndSettle();
    // Its type is the parent's, and can't be changed apart from it.
    final type = tester.widget<SegmentedButton<String>>(find.byType(SegmentedButton<String>));
    expect(type.selected, {'income'});
    expect(type.onSelectionChanged, isNull);

    await tester.tap(find.text('Save'));
    await settleWithDb(tester);

    final cats = (await tester.runAsync(FinanceRepo().categories))!;
    final bonus = cats.firstWhere((c) => c.name == 'Tips');
    expect((bonus.type, bonus.parentId), ('income', cats.firstWhere((c) => c.name == 'Salary').id));
    await tester.tap(find.widgetWithText(Tab, 'Income'));
    await tester.pumpAndSettle();
    expect(find.text('In Salary'), findsNWidgets(2), reason: 'the starter Bonus, and Tips');
  });

  testWidgets("a category a budget uses can't change type: it says which budget, and the form stays open", (tester) async {
    final repo = FinanceRepo();
    await tester.runAsync(() async {
      final gym = await repo.insertCategory(name: 'Gym', type: 'expense', color: '#000000');
      final fun = (await repo.categories()).firstWhere((c) => c.name == 'Entertainment').id;
      await repo.insertBudget(categoryIds: [fun, gym], limitFils: 1000, name: 'Leisure');
    });
    await pumpScreenWithDb(tester, const CategoriesScreen());
    final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Gym'), 300, scrollable: list);
    await tester.tap(find.text('Gym'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(SegmentedButton<String>), matching: find.text('Income')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await settleWithDb(tester);

    expect(find.text('You\'re using Gym in the budget "Leisure". Remove it from there first.'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget, reason: 'the form is still open');
    expect((await tester.runAsync(repo.categories))!.firstWhere((c) => c.name == 'Gym').type, 'expense');
  });
}
