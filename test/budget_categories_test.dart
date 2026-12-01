import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/data/backup.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/data/repo.dart';

// #33: a budget over several categories. Each ticked category counts only
// its own entries; "All categories" in the editor is a shortcut for ticking
// every one there is now, not a rule.
void main() {
  final repo = FinanceRepo();
  late LocalStore store;
  final day = DateTime(2026, 11, 3);
  late int food, groceries, transport, fun;

  Future<void> spend(int fils, int category) =>
      repo.insertTransaction(amountFils: fils, type: 'expense', date: day, description: 'x', categoryId: category);

  Future<Map<int, int>> spentById() async => {for (final p in await repo.budgetProgress(now: day)) p.budget.id: p.spentFils};

  setUp(() async {
    store = await LocalStore.openInMemoryForTest();
    LocalStore.overrideInstanceForTest(store);
    food = await repo.insertCategory(name: 'Food', type: 'expense', color: '#22c55e');
    groceries = await repo.insertCategory(name: 'Groceries', type: 'expense', color: '#22c55e', parentId: food);
    transport = await repo.insertCategory(name: 'Transport', type: 'expense', color: '#0ea5e9');
    fun = await repo.insertCategory(name: 'Fun', type: 'expense', color: '#ec4899');
    await spend(30, food);
    await spend(220, groceries);
    await spend(120, transport);
    await spend(45, fun);
  });

  test('each ticked category counts its own entries, once', () async {
    final foodAndTransport = await repo.insertBudget(categoryIds: [food, transport], limitFils: 800);
    final foodBranch = await repo.insertBudget(categoryIds: [food, groceries], limitFils: 800);
    final twice = await repo.insertBudget(categoryIds: [groceries, groceries], limitFils: 800);
    expect(await spentById(), {foodAndTransport: 150, foodBranch: 250, twice: 220});
  });

  test('a name is kept, a blank one is none, and categories keep their order', () async {
    await repo.insertBudget(categoryIds: [transport, food], limitFils: 1, name: '  Getting about  ');
    await repo.insertBudget(categoryIds: [fun], limitFils: 1, name: '   ');
    final [named, unnamed] = await repo.budgets();
    expect((named.name, named.categoryColor), ('Getting about', '#0ea5e9'));
    expect(named.categoryNames, ['Transport', 'Food']);
    expect(unnamed.name, isNull);
    expect(unnamed.categoryNames, ['Fun']);
    // What a phone on 2.7.0 shows it under.
    expect((await store.db.query('budgets')).first['category_id'], transport);
  });

  test('a main category listed with all its subcategories is named alone', () async {
    final whole = await repo.insertBudget(categoryIds: [food, groceries, transport], limitFils: 1);
    final part = await repo.insertBudget(categoryIds: [groceries, fun], limitFils: 1);
    final alone = await repo.insertBudget(categoryIds: [food], limitFils: 1);
    final names = {for (final b in await repo.budgets()) b.id: b.categoryNames};
    expect(names[whole], ['Food', 'Transport']);
    expect(names[part], ['Groceries', 'Fun']);
    expect(names[alone], ['Food'], reason: 'its own entries only: its subcategory is not listed');

    // A new subcategory under Food: the budget no longer has all of them.
    await repo.insertCategory(name: 'Coffee', type: 'expense', color: '#000000', parentId: food);
    expect((await repo.budgets()).firstWhere((b) => b.id == whole).categoryNames, ['Food', 'Groceries', 'Transport']);
  });

  test('a budget needs a category', () async {
    expect(() => repo.insertBudget(categoryIds: [], limitFils: 1), throwsArgumentError);
  });

  test('a category added later is not in a budget that had all of them', () async {
    final all = await repo.insertBudget(categoryIds: [food, groceries, transport, fun], limitFils: 1000);
    final pets = await repo.insertCategory(name: 'Pets', type: 'expense', color: '#000000');
    final coffee = await repo.insertCategory(name: 'Coffee', type: 'expense', color: '#000000', parentId: food);
    await spend(60, pets);
    await spend(15, coffee);
    expect(await spentById(), {all: 415});
  });

  test('deleting a category takes it out of budgets; the last one takes the budget', () async {
    final both = await repo.insertBudget(categoryIds: [transport, fun], limitFils: 1000);
    await repo.insertBudget(categoryIds: [fun], limitFils: 1000);

    await repo.deleteCategory(transport);
    final left = (await repo.budgets()).singleWhere((b) => b.id == both);
    expect(left.categoryIds, [fun]);
    expect((await store.db.query('budgets', where: 'id = ?', whereArgs: [both])).single['category_id'], fun);

    await repo.deleteCategory(fun);
    expect(await repo.budgets(), isEmpty);
    expect((await store.db.query('tombstones', where: "tbl = 'budgets'")), hasLength(2));
  });

  test("a deleted subcategory's entries count where its parent is ticked", () async {
    final b = await repo.insertBudget(categoryIds: [food, transport], limitFils: 1000);
    await repo.deleteCategory(groceries);
    expect(await spentById(), {b: 370});
  });

  test('a budget written without a list (2.7.0) gets its category and its subcategories, as there', () async {
    await store.insertRow('budgets', {'category_id': food, 'limit_fils': 1000, 'period': 'monthly'});
    await LocalStore.fillBudgetCategoriesIn(store.db);
    expect((await repo.budgets()).single.categoryIds, [food, groceries]);
    expect((await repo.budgetProgress(now: day)).single.spentFils, 250);
  });

  group('backup', () {
    test('keeps the categories and the name', () async {
      await repo.insertBudget(categoryIds: [fun, food], limitFils: 1000, name: 'Weekend');
      final json = await Backup.export(store);
      await repo.deleteCategory(fun);
      await Backup.import(store, json);
      final b = (await repo.budgets()).single;
      expect(b.name, 'Weekend');
      expect(b.categoryNames, ['Fun', 'Food']);
    });

    test('a budget from a file before version 6 gets its subcategories, as on upgrade', () async {
      await repo.insertBudget(categoryIds: [food], limitFils: 1000);
      final doc = jsonDecode(await Backup.export(store)) as Map<String, dynamic>;
      doc['version'] = 5;
      for (final b in (doc['tables'] as Map)['budgets'] as List) {
        (b as Map).remove('category_ids');
        b.remove('name');
      }
      await Backup.import(store, jsonEncode(doc));
      final b = (await repo.budgets()).single;
      expect(b.categoryIds, [food, groceries]);
      expect(b.categoryNames, ['Food'], reason: 'the whole branch, named by its main category');
    });

    test('drops categories the file does not have, and refuses a list that is not one', () async {
      await repo.insertBudget(categoryIds: [fun], limitFils: 1000);
      final doc = jsonDecode(await Backup.export(store)) as Map<String, dynamic>;
      final budget = ((doc['tables'] as Map)['budgets'] as List).single as Map;
      budget['category_ids'] = '[$fun, 999]';
      await Backup.import(store, jsonEncode(doc));
      expect((await repo.budgets()).single.categoryIds, [fun]);

      budget['category_ids'] = 'Fun';
      await expectLater(Backup.import(store, jsonEncode(doc)), throwsA(isA<BackupException>()));
    });
  });

  group("a category's type can't change while a budget lists it", () {
    test('its own, or its parent\'s, which its subcategories follow', () async {
      final b = await repo.insertBudget(categoryIds: [transport, groceries], limitFils: 1);
      await expectLater(repo.updateCategory(transport, name: 'Transport', type: 'income', color: '#0ea5e9'),
          throwsA(isA<CategoryInBudget>().having((e) => (e.category, e.budget.id), 'what', ('Transport', b))));
      await expectLater(repo.updateCategory(food, name: 'Food', type: 'income', color: '#22c55e'),
          throwsA(isA<CategoryInBudget>().having((e) => e.category, 'category', 'Groceries')));
      expect({for (final c in await repo.categories()) c.name: c.type}.values.toSet(), {'expense'}, reason: 'nothing changed');
    });

    test('nor by moving it under a category of the other type', () async {
      await repo.insertBudget(categoryIds: [fun], limitFils: 1);
      final salary = await repo.insertCategory(name: 'Salary', type: 'income', color: '#000000');
      await expectLater(repo.updateCategory(fun, name: 'Fun', type: 'expense', color: '#ec4899', parentId: salary), throwsA(isA<CategoryInBudget>()));
    });

    test('a rename, or a category no budget lists, is fine', () async {
      await repo.insertBudget(categoryIds: [transport], limitFils: 1);
      await repo.updateCategory(transport, name: 'Travel', type: 'expense', color: '#0ea5e9');
      await repo.updateCategory(fun, name: 'Fun', type: 'income', color: '#ec4899');
      expect((await repo.categories()).firstWhere((c) => c.id == fun).type, 'income');
    });
  });
}
