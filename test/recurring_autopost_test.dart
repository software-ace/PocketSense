import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/screens/recurring_screen.dart';

import 'helpers/screen_with_db.dart';

// #39: recurring items add themselves to Activity on their due dates.
void main() {
  late LocalStore store;
  final repo = FinanceRepo();
  String describe(String d) => '$d (recurring)';

  setUp(() async {
    store = await LocalStore.openInMemoryForTest();
    LocalStore.overrideInstanceForTest(store);
  });

  // Rent, monthly on the 1st at 09:00, adding itself from [from].
  Future<int> rent({DateTime? anchor, DateTime? from, bool autoPost = true, int dueMinutes = 9 * 60}) async {
    final id = await repo.insertRecurring(
        description: 'Rent', amountFils: 450000, frequency: 'monthly', anchorDate: anchor ?? DateTime(2026, 1, 1), dueMinutes: dueMinutes, autoPost: autoPost);
    if (from != null) await store.db.update('recurring_expenses', {'auto_from': LocalStore.localStamp(from)}, where: 'id = ?', whereArgs: [id]);
    return id;
  }

  Future<int> run(DateTime now) => repo.postDueRecurring(describe: describe, now: now);
  Future<List<String>> dates() async => [for (final t in (await repo.transactions()).reversed) t.date.toIso8601String().substring(0, 10)];

  test('adds an occurrence at its time, dated its day, as a fixed uid; running again adds nothing', () async {
    await rent(from: DateTime(2026, 11, 15, 12));
    expect(await run(DateTime(2026, 12, 1, 8, 59)), 0, reason: 'not yet 09:00');
    expect(await run(DateTime(2026, 12, 1, 9)), 1);
    expect(await run(DateTime(2026, 12, 1, 9, 30)), 0);

    final t = (await repo.transactions()).single;
    expect((t.description, t.amountFils, t.type, t.date), ('Rent (recurring)', 450000, 'expense', DateTime(2026, 12, 1)));
    final uid = (await store.db.query('recurring_expenses')).single['uid'];
    expect((await store.db.query('transactions')).single['uid'], 'rec:$uid:2026-12-01');
  });

  test('after months with the phone off, each goes in on its own date, none from before it started', () async {
    await rent(from: DateTime(2026, 9, 15));
    expect(await run(DateTime(2026, 12, 2)), 3);
    expect(await dates(), ['2026-10-01', '2026-11-01', '2026-12-01']);
  });

  test('one deleted on purpose stays deleted; one edited stays as edited', () async {
    await rent(from: DateTime(2026, 9, 15));
    await run(DateTime(2026, 11, 2));
    final [nov, oct] = await repo.transactions();
    await repo.deleteTransaction(oct.id);
    await repo.updateTransaction(nov.id, amountFils: 400000, type: 'expense', date: nov.date, description: nov.description);

    expect(await run(DateTime(2026, 11, 3)), 0);
    expect((await repo.transactions()).map((t) => (t.date.month, t.amountFils)), [(11, 400000)]);
  });

  test('turned off, or paused, it adds nothing', () async {
    final off = await rent(from: DateTime(2026, 9, 15), autoPost: false);
    expect(await run(DateTime(2026, 12, 2)), 0);
    await store.db.delete('recurring_expenses', where: 'id = ?', whereArgs: [off]);

    final paused = await rent(from: DateTime(2026, 9, 15));
    await store.db.update('recurring_expenses', {'active': 0}, where: 'id = ?', whereArgs: [paused]);
    expect(await run(DateTime(2026, 12, 2)), 0);
  });

  test("resuming a paused item doesn't fill in the pause", () async {
    final now = DateTime.now();
    final id = await rent(anchor: DateTime(now.year - 1, now.month, 1), from: DateTime(now.year - 1, now.month, 2));
    await store.db.update('recurring_expenses', {'active': 0}, where: 'id = ?', whereArgs: [id]);
    await repo.updateRecurring(id, description: 'Rent', amountFils: 450000, frequency: 'monthly', anchorDate: DateTime(now.year - 1, now.month, 1), dueMinutes: 9 * 60, active: true);
    await run(DateTime(now.year, now.month + 2, 2));
    expect((await repo.transactions()).every((t) => t.date.isAfter(now)), isTrue, reason: 'only what fell due after resuming');
    expect(await repo.transactions(), hasLength(inInclusiveRange(1, 2)));
  });

  test('a new schedule starts over: moving the due day later in the month adds no second one', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final before = DateTime(today.year, today.month, today.day - 3);
    final id = await rent(anchor: before, from: DateTime(today.year, today.month, today.day - 5), dueMinutes: 0);
    expect(await run(now), 1, reason: 'three days ago');

    final moved = DateTime(today.year, today.month, today.day - 1);
    await repo.updateRecurring(id, description: 'Rent', amountFils: 450000, frequency: 'monthly', anchorDate: moved, dueMinutes: 0);
    expect(await run(now.add(const Duration(hours: 1))), 0, reason: 'yesterday was before the new schedule');
  });

  test('paid early, the next due date is that payment: it is not added again then', () async {
    await rent(from: DateTime(2026, 11, 1));
    await run(DateTime(2026, 11, 28, 10)); // November's is in
    final r = (await repo.recurring()).single;
    await repo.postRecurring(r, description: 'Rent (recurring)', now: DateTime(2026, 11, 28, 10));

    expect(await run(DateTime(2026, 12, 1, 10)), 0, reason: "December's was paid on the 28th");
    expect(await dates(), ['2026-11-01', '2026-11-28']);
    expect((await store.db.query('transactions', orderBy: 'date DESC')).first['uid'], endsWith(':2026-12-01'));
  });

  test("not set to add itself, posting records this period's if it isn't in yet", () async {
    await rent(from: DateTime(2026, 11, 1), autoPost: false);
    final r = (await repo.recurring()).single;
    await repo.postRecurring(r, description: 'Rent (recurring)', now: DateTime(2026, 11, 20));
    await repo.postRecurring(r, description: 'Rent (recurring)', now: DateTime(2026, 11, 21));
    final uids = [for (final t in await store.db.query('transactions', orderBy: 'date')) (t['uid'] as String).split(':').last];
    expect(uids, ['2026-11-01', '2026-12-01']);
  });

  test('an item from a device without #39 starts when first seen, with nothing from before', () async {
    final id = await rent();
    await store.db.update('recurring_expenses', {'auto_from': null}, where: 'id = ?', whereArgs: [id]);
    expect(await run(DateTime(2026, 12, 2)), 0);
    expect((await store.db.query('recurring_expenses')).single['auto_from'], '2026-12-02T00:00:00');
    expect(await run(DateTime(2027, 1, 2)), 1);
  });

  test('an unreadable auto_from (a hand-edited file) restarts that item, without stopping the others', () async {
    final bad = await rent(from: DateTime(2026, 11, 15));
    await store.db.update('recurring_expenses', {'auto_from': 0}, where: 'id = ?', whereArgs: [bad]);
    await repo.insertRecurring(description: 'Gym', amountFils: 25000, frequency: 'monthly', anchorDate: DateTime(2026, 1, 1), dueMinutes: 9 * 60);
    await store.db.update('recurring_expenses', {'auto_from': '2026-11-15T00:00:00'}, where: "description = 'Gym'");

    expect(await run(DateTime(2026, 12, 1, 10)), 1, reason: 'Gym goes in; Rent starts now');
    expect((await repo.transactions()).single.description, 'Gym (recurring)');
    expect((await store.db.query('recurring_expenses', where: 'id = ?', whereArgs: [bad])).single['auto_from'], '2026-12-01T10:00:00');
  });

  group('the form', () {
    setUp(useSeededTestDb);

    testWidgets('adds itself by default, says so in the list, and can be turned off', (tester) async {
      await tester.runAsync(() => repo.insertRecurring(description: 'Gym', amountFils: 25000, frequency: 'monthly', anchorDate: DateTime(2026, 1, 5)));
      await pumpScreenWithDb(tester, const RecurringScreen());
      expect(find.textContaining('Automatic'), findsOneWidget);

      await tester.tap(find.text('Gym'));
      await settleWithDb(tester);
      final toggle = find.widgetWithText(SwitchListTile, 'Add automatically');
      await tester.ensureVisible(toggle);
      expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
      await tester.tap(toggle);
      await tester.pump();
      await tester.tap(find.text('Save'));
      await settleWithDb(tester);

      expect((await tester.runAsync(repo.recurring))!.single.autoPost, isFalse);
      expect(find.textContaining('Automatic'), findsNothing);
    });
  });
}
