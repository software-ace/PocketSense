import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/models/default_categories.dart';
import 'package:pocket_sense/data/backup.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/sync/merge.dart';

/// Devices in one test, with the watermarks the peers table would keep.
class Mesh {
  final _sent = <(LocalStore, LocalStore), int>{};

  /// One direction of a sync: [from]'s changes since last time, into [to].
  Future<int> send(LocalStore from, LocalStore to) async {
    final changes = await Merge.changesSince(from, _sent[(from, to)] ?? 0);
    final n = await Merge.apply(to, changes);
    _sent[(from, to)] = changes['up_to'] as int;
    return n;
  }

  Future<void> sync(LocalStore a, LocalStore b) async {
    await send(a, b);
    await send(b, a);
  }

  /// Syncs every pair until nothing changes any more.
  Future<void> settle(List<LocalStore> stores) async {
    for (var round = 0; round < 10; round++) {
      var changed = 0;
      for (final a in stores) {
        for (final b in stores) {
          if (a != b) changed += await send(a, b);
        }
      }
      if (changed == 0) return;
    }
    fail('did not settle');
  }
}

/// Everything a user can see, keyed by uid and with categories and loans by
/// uid, so two devices' databases can be compared.
Future<Map<String, Object>> snapshot(LocalStore s) async {
  final categories = {for (final r in await s.db.query('categories')) r['id']: r['uid']};
  final uids = {
    'category_id': categories,
    'parent_id': categories,
    'loan_id': {for (final r in await s.db.query('loans')) r['id']: r['uid']},
  };
  return {
    for (final t in LocalStore.syncedTables)
      t: {
        for (final r in await s.db.query(t))
          r['uid']: {
            for (final e in r.entries)
              if (e.key == 'category_ids')
                e.key: [for (final id in LocalStore.decodeIds(e.value)) categories[id]]
              else if (!{'id', 'seq', 'uid'}.contains(e.key))
                e.key: uids[e.key]?[e.value] ?? e.value,
          },
      },
  };
}

Future<int> category(LocalStore s, String name) =>
    s.insertRow('categories', {'name': name, 'type': 'expense', 'color': '#000000'});

Future<int> entry(LocalStore s, {int? categoryId, int? loanId, int fils = 100}) => s.insertRow('transactions', {
      'amount_fils': fils,
      'type': 'expense',
      'date': '2026-09-01',
      'description': 'x',
      'category_id': categoryId,
      'loan_id': loanId,
    });

Future<int> loan(LocalStore s, String person) => s.insertRow('loans', {'direction': 'lent', 'person': person});

/// As FinanceRepo.deleteLoan: its entries go with it.
Future<void> deleteLoan(LocalStore s, int id) => s.write((txn) async {
      for (final e in await txn.query('transactions', columns: ['id'], where: 'loan_id = ?', whereArgs: [id])) {
        await s.deleteIn(txn, 'transactions', e['id'] as int);
      }
      await s.deleteIn(txn, 'loans', id);
    });

/// Two devices' clocks only order changes a millisecond or more apart;
/// within one, the node id decides.
Future<void> later() => Future.delayed(const Duration(milliseconds: 2));

// SYNC_FUZZ_SEEDS=2000 flutter test test/sync_merge_test.dart --timeout none
final fuzzSeeds = int.tryParse(Platform.environment['SYNC_FUZZ_SEEDS'] ?? '') ?? 15;

void main() {
  test('starter categories are the same rows on every device', () async {
    final a = await LocalStore.openInMemoryForTest(seed: true);
    final b = await LocalStore.openInMemoryForTest(seed: true, categoryNames: {'groceries': 'بقالة'});
    expect((await b.db.query('categories', where: "name = 'بقالة'")).single['uid'], 'default:groceries');

    await Mesh().settle([a, b]);

    expect(await a.db.query('categories'), hasLength(defaultCategories.length + defaultSubcategories.length));
    expect(await snapshot(a), await snapshot(b));
  });

  test("a device set up later doesn't undo a starter category renamed or deleted before", () async {
    final a = await LocalStore.openInMemoryForTest(seed: true);
    final coffee = (await a.db.query('categories', where: "uid = 'default:coffee'")).single['id'] as int;
    final transport = (await a.db.query('categories', where: "uid = 'default:transport'")).single['id'] as int;
    await a.updateRow('categories', coffee, {'name': 'Café'});
    await a.deleteRow('categories', transport);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final b = await LocalStore.openInMemoryForTest(seed: true);

    await Mesh().settle([a, b]);

    for (final s in [a, b]) {
      expect((await s.db.query('categories', where: "uid = 'default:coffee'")).single['name'], 'Café');
      expect(await s.db.query('categories', where: "uid = 'default:transport'"), isEmpty);
    }
  });

  test('edits, deletes and cascades reach the other device', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    final mesh = Mesh();
    final food = await category(a, 'Food');
    final tx = await entry(a, categoryId: food);
    await a.insertRow('budgets', {'category_id': food, 'limit_fils': 1000, 'period': 'monthly'});
    await mesh.sync(a, b);
    expect(await b.db.query('budgets'), hasLength(1));

    await a.updateRow('transactions', tx, {'amount_fils': 250});
    await a.deleteRow('categories', food);
    await mesh.sync(a, b);

    final bTx = (await b.db.query('transactions')).single;
    expect(bTx['amount_fils'], 250);
    expect(bTx['category_id'], isNull);
    expect(await b.db.query('budgets'), isEmpty);
    expect(await snapshot(a), await snapshot(b));
  });

  test('the newer edit wins, whichever device syncs first', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    final mesh = Mesh();
    final tx = await entry(a);
    await mesh.sync(a, b);
    final bId = (await b.db.query('transactions')).single['id'] as int;

    await a.updateRow('transactions', tx, {'amount_fils': 1});
    await later();
    await b.updateRow('transactions', bId, {'amount_fils': 2});
    await mesh.sync(a, b);

    expect((await a.db.query('transactions')).single['amount_fils'], 2);
    expect(await snapshot(a), await snapshot(b));
  });

  test('a deleted entry stays deleted, an edit after the delete brings it back', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    final mesh = Mesh();
    final tx = await entry(a);
    await mesh.sync(a, b);
    final bId = (await b.db.query('transactions')).single['id'] as int;

    await b.updateRow('transactions', bId, {'amount_fils': 7});
    await later();
    await a.deleteRow('transactions', tx);
    await mesh.sync(a, b);
    expect(await b.db.query('transactions'), isEmpty);
    expect(await a.db.query('transactions'), isEmpty);

    final tx2 = await entry(a);
    await mesh.sync(a, b);
    await a.deleteRow('transactions', tx2);
    await later();
    await b.updateRow('transactions', (await b.db.query('transactions')).single['id'] as int, {'amount_fils': 9});
    await mesh.sync(a, b);
    expect((await a.db.query('transactions')).single['amount_fils'], 9);
    expect(await snapshot(a), await snapshot(b));
  });

  test('two categories with one name merge, keeping both sides\' entries', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    await entry(a, categoryId: await category(a, 'Coffee'));
    final bCoffee = await category(b, 'coffee');
    await entry(b, categoryId: bCoffee);
    await b.insertRow('budgets', {'category_id': bCoffee, 'limit_fils': 1000, 'period': 'monthly'});

    await Mesh().settle([a, b]);

    for (final s in [a, b]) {
      final cats = await s.db.query('categories');
      expect(cats, hasLength(1));
      final txs = await s.db.query('transactions');
      expect(txs, hasLength(2));
      expect(txs.map((t) => t['category_id']), everyElement(cats.single['id']));
      expect(await s.db.query('budgets'), hasLength(1));
    }
    expect(await snapshot(a), await snapshot(b));
  });

  test('a category deleted and re-created under the same name syncs cleanly', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    final mesh = Mesh();
    await category(a, 'Coffee');
    await mesh.sync(a, b);
    await a.deleteRow('categories', (await a.db.query('categories')).single['id'] as int);
    await category(a, 'Coffee');
    await mesh.sync(a, b);
    expect(await snapshot(a), await snapshot(b));
    expect(await b.db.query('categories'), hasLength(1));
  });

  test('loans and their entries sync with the link between them', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    final mesh = Mesh();
    final ahmad = await loan(a, 'Ahmad');
    await entry(a, loanId: ahmad, fils: 200);
    await mesh.sync(a, b);

    final bLoan = (await b.db.query('loans')).single;
    expect(bLoan['person'], 'Ahmad');
    expect((await b.db.query('transactions')).single['loan_id'], bLoan['id']);
    expect(await snapshot(a), await snapshot(b));
  });

  test('a repayment recorded while the loan was deleted elsewhere keeps its money and loses the link', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    final mesh = Mesh();
    final aLoan = await loan(a, 'Sara');
    await entry(a, loanId: aLoan, fils: 100);
    await mesh.sync(a, b);

    await deleteLoan(a, aLoan);
    await entry(b, loanId: (await b.db.query('loans')).single['id'] as int, fils: 30);
    await Mesh().settle([a, b]);

    for (final s in [a, b]) {
      expect(await s.db.query('loans'), isEmpty);
      final txs = await s.db.query('transactions');
      expect(txs.map((t) => (t['amount_fils'], t['loan_id'])), [(30, null)]);
    }
    expect(await snapshot(a), await snapshot(b));
  });

  test('a loan with a direction this version doesn\'t know is refused', () async {
    final a = await LocalStore.openInMemoryForTest();
    final bad = {
      'tables': {
        'loans': [
          {'uid': 'u', 'hlc': '000000000000001-0000-ab', 'direction': 'gifted', 'person': 'X'},
        ],
      },
      'tombstones': [],
    };
    await expectLater(Merge.apply(a, bad), throwsA(isA<SyncDataException>()));
  });

  test('changes travel on through a device in between', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    final c = await LocalStore.openInMemoryForTest();
    final mesh = Mesh();
    await entry(a);
    await mesh.sync(a, b);
    await entry(c, fils: 5);
    await mesh.sync(b, c);
    await mesh.sync(a, b);
    for (final s in [a, b, c]) {
      expect(await s.db.query('transactions'), hasLength(2));
    }
  });

  test('importing a backup replaces the data on paired devices too', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    final mesh = Mesh();
    await entry(a, fils: 1);
    final saved = await Backup.export(a);
    await entry(a, fils: 2);
    await mesh.sync(a, b);
    expect(await b.db.query('transactions'), hasLength(2));

    await Backup.import(a, saved);
    await mesh.sync(a, b);

    expect((await b.db.query('transactions')).map((r) => r['amount_fils']), [1]);
    expect(await snapshot(a), await snapshot(b));
  });

  test('bad rows from a peer are refused and change nothing', () async {
    final a = await LocalStore.openInMemoryForTest();
    final good = await Merge.changesSince(a, 0);
    for (final bad in [
      {'tables': {'transactions': [{'uid': 'u', 'hlc': 'nope', 'amount_fils': 1, 'type': 'expense', 'date': '2026-01-01', 'description': ''}]}, 'tombstones': []},
      {'tables': {'transactions': [{'uid': 'u', 'hlc': '000000000000001-0000-ab', 'amount_fils': '1', 'type': 'expense', 'date': '2026-01-01', 'description': ''}]}, 'tombstones': []},
      {'tables': {'transactions': [{'uid': 'u', 'hlc': '000000000000001-0000-ab', 'amount_fils': 1, 'type': 'gift', 'date': '2026-01-01', 'description': ''}]}, 'tombstones': []},
      {'tables': {}, 'tombstones': [{'tbl': 'peers', 'uid': 'u', 'hlc': '000000000000001-0000-ab'}]},
      'not a map',
    ]) {
      await expectLater(Merge.apply(a, bad), throwsA(isA<SyncDataException>()), reason: '$bad');
    }
    expect(await Merge.changesSince(a, 0), good);
  });

  test('random edits on three devices converge', () async {
    for (var seed = 0; seed < fuzzSeeds; seed++) {
      final rng = Random(seed);
      final stores = [for (var i = 0; i < 3; i++) await LocalStore.openInMemoryForTest(seed: true)];
      final mesh = Mesh();
      const names = ['Coffee', 'coffee', 'Rent', 'Fuel', 'Gifts'];
      for (var step = 0; step < 120; step++) {
        final s = stores[rng.nextInt(3)];
        final cats = [for (final r in await s.db.query('categories')) r['id'] as int];
        final txs = [for (final r in await s.db.query('transactions')) r['id'] as int];
        final budgets = [for (final r in await s.db.query('budgets')) r['id'] as int];
        final loans = [for (final r in await s.db.query('loans')) r['id'] as int];
        T pick<T>(List<T> l) => l[rng.nextInt(l.length)];
        try {
          switch (rng.nextInt(13)) {
            case 0:
              await category(s, pick(names));
            case 1 when cats.isNotEmpty:
              await s.updateRow('categories', pick(cats), {'name': pick(names)});
            case 2 when cats.isNotEmpty:
              await s.deleteRow('categories', pick(cats));
            case 3 || 4:
              await entry(s, categoryId: cats.isEmpty || rng.nextBool() ? null : pick(cats), fils: rng.nextInt(1000));
            case 5 when txs.isNotEmpty:
              await s.updateRow('transactions', pick(txs), {'amount_fils': rng.nextInt(1000), if (cats.isNotEmpty) 'category_id': pick(cats)});
            case 6 when txs.isNotEmpty:
              await s.deleteRow('transactions', pick(txs));
            case 7 when cats.isNotEmpty:
              // Half as 2.7.0 wrote them (one category, no list).
              final picked = [for (var i = rng.nextInt(3); i >= 0; i--) pick(cats)];
              await s.insertRow('budgets', {
                'category_id': picked.first, 'limit_fils': rng.nextInt(1000), 'period': 'monthly',
                if (rng.nextBool()) 'category_ids': LocalStore.encodeIds(picked),
              });
            case 8 when budgets.isNotEmpty:
              await s.deleteRow('budgets', pick(budgets));
            case 9:
              final a = pick(stores), b = pick(stores);
              if (a != b) await mesh.sync(a, b);
            case 10:
              await loan(s, pick(names));
            case 11 when loans.isNotEmpty:
              await entry(s, loanId: pick(loans), fils: rng.nextInt(1000));
            case 12 when loans.isNotEmpty:
              await deleteLoan(s, pick(loans));
          }
        } on Exception catch (e) {
          // A local name clash, refused as the UI would.
          if (!'$e'.contains('UNIQUE')) rethrow;
        }
      }
      await mesh.settle(stores);
      final first = await snapshot(stores[0]);
      for (final s in stores.skip(1)) {
        expect(await snapshot(s), first, reason: 'seed $seed');
      }
    }
  });

  test('a recurring occurrence added on two devices is one entry (#39)', () async {
    final a = await LocalStore.openInMemoryForTest();
    final b = await LocalStore.openInMemoryForTest();
    addTearDown(() => LocalStore.overrideInstanceForTest(a));
    final mesh = Mesh();
    await a.insertRow('recurring_expenses', {
      'description': 'Rent', 'amount_fils': 450000, 'type': 'expense', 'frequency': 'monthly', 'anchor_date': '2026-01-01',
      'due_time': 540, 'auto_post': 1, 'auto_from': '2026-11-15T00:00:00',
    });
    await mesh.sync(a, b);
    for (final s in [a, b]) {
      LocalStore.overrideInstanceForTest(s);
      expect(await FinanceRepo().postDueRecurring(describe: (d) => d, now: DateTime(2026, 12, 1, 10)), 1);
    }
    await mesh.sync(a, b);
    for (final s in [a, b]) {
      expect(await s.db.query('transactions'), hasLength(1));
    }
    expect(await snapshot(a), await snapshot(b));

    // Deleted on one, it stays deleted on both, however often either runs.
    await a.deleteRow('transactions', (await a.db.query('transactions')).single['id'] as int);
    await mesh.sync(a, b);
    for (final s in [a, b]) {
      LocalStore.overrideInstanceForTest(s);
      expect(await FinanceRepo().postDueRecurring(describe: (d) => d, now: DateTime(2026, 12, 1, 11)), 0);
      expect(await s.db.query('transactions'), isEmpty);
    }
  });

  test('a new schedule from a 2.7.0 phone restarts automatic adding, so its old dates are not added too (#39)', () async {
    final a = await LocalStore.openInMemoryForTest();
    addTearDown(() => LocalStore.overrideInstanceForTest(a));
    final id = await a.insertRow('recurring_expenses', {
      'description': 'Rent', 'amount_fils': 450000, 'type': 'expense', 'frequency': 'monthly', 'anchor_date': '2026-01-01',
      'due_time': 540, 'auto_post': 1, 'auto_from': '2026-11-15T00:00:00',
    });
    final row = (await a.db.query('recurring_expenses', where: 'id = ?', whereArgs: [id])).single;
    // What 2.7.0 sends: no auto_post or auto_from.
    Map<String, Object?> old(String anchor, String hlc) => {
          'tables': {
            'recurring_expenses': [
              {
                'uid': row['uid'], 'hlc': hlc, 'description': 'Rent', 'amount_fils': 450000, 'type': 'expense', 'frequency': 'monthly',
                'anchor_date': anchor, 'due_time': 540, 'active': 1, 'account_uid': LocalStore.cashUid,
              },
            ],
          },
          'tombstones': [],
        };

    await Merge.apply(a, old('2026-01-01', '900000000000000-0000-aa'));
    expect((await a.db.query('recurring_expenses')).single['auto_from'], '2026-11-15T00:00:00', reason: 'same schedule: kept');

    await Merge.apply(a, old('2026-01-05', '900000000000001-0000-aa'));
    final restarted = DateTime.parse((await a.db.query('recurring_expenses')).single['auto_from'] as String);
    expect(DateTime.now().difference(restarted).inMinutes.abs(), lessThan(5), reason: 'moved to the 5th: from now');
  });

  group('budgets over several categories (#33)', () {
    Future<int> id(LocalStore s, String name) async => (await s.db.query('categories', where: 'name = ?', whereArgs: [name])).single['id'] as int;
    Future<List<String>> listed(LocalStore s) async {
      final names = {for (final c in await s.db.query('categories')) c['id']: c['name'] as String};
      return [for (final i in LocalStore.decodeIds((await s.db.query('budgets')).single['category_ids'])) names[i]!];
    }

    test('the list syncs, and a category deleted on one device leaves it on both', () async {
      final a = await LocalStore.openInMemoryForTest();
      final b = await LocalStore.openInMemoryForTest();
      final mesh = Mesh();
      final food = await category(a, 'Food'), transport = await category(a, 'Transport'), fun = await category(a, 'Fun');
      await a.insertRow('budgets', {
        'category_id': food, 'category_ids': LocalStore.encodeIds([food, transport, fun]),
        'name': 'Most things', 'limit_fils': 1000, 'period': 'monthly',
      });
      await mesh.sync(a, b);
      expect(await listed(b), ['Food', 'Transport', 'Fun']);
      expect((await b.db.query('budgets')).single['name'], 'Most things');

      await b.deleteRow('categories', await id(b, 'Food'));
      await mesh.sync(a, b);
      for (final s in [a, b]) {
        expect(await listed(s), ['Transport', 'Fun']);
      }
      expect(await snapshot(a), await snapshot(b));
    });

    test('an edit made while apart drops a category the other device deleted', () async {
      final a = await LocalStore.openInMemoryForTest();
      final b = await LocalStore.openInMemoryForTest();
      final mesh = Mesh();
      final food = await category(a, 'Food'), fun = await category(a, 'Fun');
      final budget = await a.insertRow('budgets', {'category_id': food, 'category_ids': LocalStore.encodeIds([food, fun]), 'limit_fils': 1, 'period': 'monthly'});
      await mesh.sync(a, b);

      await b.deleteRow('categories', await id(b, 'Fun'));
      await later();
      await a.updateRow('budgets', budget, {'limit_fils': 2});
      await Mesh().settle([a, b]);
      for (final s in [a, b]) {
        expect(await listed(s), ['Food']);
        expect((await s.db.query('budgets')).single['limit_fils'], 2);
      }
      expect(await snapshot(a), await snapshot(b));
    });

    test('a budget from a phone on 2.7.0 keeps the list here, unless its category changed', () async {
      final a = await LocalStore.openInMemoryForTest();
      final b = await LocalStore.openInMemoryForTest();
      final food = await category(a, 'Food'), fun = await category(a, 'Fun');
      final car = await category(a, 'Car');
      await a.insertRow('categories', {'name': 'Fuel', 'type': 'expense', 'color': '#000000', 'parent_id': car});
      await a.insertRow('budgets', {'category_id': fun, 'category_ids': LocalStore.encodeIds([fun, food]), 'limit_fils': 1, 'period': 'monthly'});
      await Mesh().sync(a, b);

      // What 2.7.0 sends: no list, no name, one category.
      final row = Map<String, Object?>.of(((await Merge.changesSince(b, 0))['tables'] as Map)['budgets'].single as Map<String, Object?>)
        ..remove('category_uids')
        ..remove('name');
      Map<String, Object?> old(String hlc, String categoryUid, int limit) => {
            'tables': {'budgets': [{...row, 'hlc': hlc, 'category_uid': categoryUid, 'limit_fils': limit}]},
            'tombstones': [],
          };
      final uid = {for (final c in await a.db.query('categories')) c['name']: c['uid'] as String};

      await Merge.apply(a, old('900000000000000-0000-0aa', uid['Food']!, 5));
      expect(await listed(a), ['Food', 'Fun']);
      expect((await a.db.query('budgets')).single['limit_fils'], 5);

      await Merge.apply(a, old('900000000000001-0000-0aa', uid['Car']!, 5));
      expect(await listed(a), ['Car', 'Fuel'], reason: 'what a Car budget meant on 2.7.0');
    });
  });

  group('subcategories', () {
    Future<int> id(LocalStore s, String name) async => (await s.db.query('categories', where: 'name = ?', whereArgs: [name])).single['id'] as int;
    Future<String?> parentName(LocalStore s, String name) async {
      final p = (await s.db.query('categories', where: 'name = ?', whereArgs: [name])).single['parent_id'];
      return p == null ? null : (await s.db.query('categories', where: 'id = ?', whereArgs: [p])).single['name'] as String;
    }
    Future<void> under(LocalStore s, String child, String parent) async => s.updateRow('categories', await id(s, child), {'parent_id': await id(s, parent)});
    // Two levels on every device, whatever the edits.
    Future<void> expectTwoLevels(LocalStore s) async {
      final rows = await s.db.query('categories');
      final byId = {for (final r in rows) r['id']: r};
      for (final r in rows.where((r) => r['parent_id'] != null)) {
        expect(byId[r['parent_id']]?['parent_id'], isNull, reason: '${r['name']} is under a subcategory');
      }
    }

    test('a subcategory sent before its parent still lands under it', () async {
      final a = await LocalStore.openInMemoryForTest(), b = await LocalStore.openInMemoryForTest();
      await category(a, 'Fuel'); // older, so it's sent first
      await category(a, 'Car');
      await under(a, 'Fuel', 'Car');

      await Mesh().settle([a, b]);

      expect(await parentName(b, 'Fuel'), 'Car');
      expect(await snapshot(a), await snapshot(b));
    });

    test('two phones that put each under the other end with a two-level tree, the same on both', () async {
      final a = await LocalStore.openInMemoryForTest(), b = await LocalStore.openInMemoryForTest();
      final mesh = Mesh();
      await category(a, 'X');
      await category(a, 'Y');
      await category(a, 'Z');
      await mesh.settle([a, b]);
      await under(a, 'X', 'Y'); // a cycle, made on two phones at once
      await under(b, 'Y', 'X');
      await later();
      await under(a, 'Z', 'X'); // and a third level
      await mesh.settle([a, b]);

      await expectTwoLevels(a);
      await expectTwoLevels(b);
      expect(await snapshot(a), await snapshot(b));
    });

    test('a parent made on two phones is merged, and both subcategories follow it', () async {
      final a = await LocalStore.openInMemoryForTest(), b = await LocalStore.openInMemoryForTest();
      for (final (s, sub) in [(a, 'Fuel'), (b, 'Tolls')]) {
        await category(s, 'Car');
        await category(s, sub);
        await under(s, sub, 'Car');
      }

      await Mesh().settle([a, b]);

      for (final s in [a, b]) {
        expect(await parentName(s, 'Fuel'), 'Car');
        expect(await parentName(s, 'Tolls'), 'Car');
      }
      expect(await snapshot(a), await snapshot(b));
    });

    test("a subcategory's entries move up to its parent when it's deleted, on every device", () async {
      final a = await LocalStore.openInMemoryForTest(), b = await LocalStore.openInMemoryForTest();
      final mesh = Mesh();
      await category(a, 'Car');
      final fuel = await category(a, 'Fuel');
      await under(a, 'Fuel', 'Car');
      await entry(a, categoryId: fuel);
      await mesh.settle([a, b]);
      await entry(b, categoryId: await id(b, 'Fuel')); // added there meanwhile

      await a.deleteRow('categories', fuel);
      await mesh.settle([a, b]);

      for (final s in [a, b]) {
        expect({for (final t in await s.db.query('transactions')) t['category_id']}, {await id(s, 'Car')});
      }
      expect(await snapshot(a), await snapshot(b));
    });

    test("a subcategory added while its parent's type changed on the other phone takes the new type", () async {
      final a = await LocalStore.openInMemoryForTest(), b = await LocalStore.openInMemoryForTest();
      final mesh = Mesh();
      await category(a, 'Car');
      await mesh.settle([a, b]);
      await a.updateRow('categories', await id(a, 'Car'), {'type': 'income'});
      await category(b, 'Fuel'); // expense, under what b still thinks is expense
      await under(b, 'Fuel', 'Car');

      await mesh.settle([a, b]);

      for (final s in [a, b]) {
        expect((await s.db.query('categories', where: "name = 'Fuel'")).single['type'], 'income');
      }
      expect(await snapshot(a), await snapshot(b));
    });

    test('a subcategory added under a parent deleted on the other phone ends top-level', () async {
      final a = await LocalStore.openInMemoryForTest(), b = await LocalStore.openInMemoryForTest();
      final mesh = Mesh();
      await category(a, 'Car');
      await mesh.settle([a, b]);
      await a.deleteRow('categories', await id(a, 'Car'));
      await category(b, 'Tolls');
      await under(b, 'Tolls', 'Car');

      await mesh.settle([a, b]);

      expect(await a.db.query('categories', where: "name = 'Car'"), isEmpty);
      expect(await parentName(a, 'Tolls'), isNull);
      expect(await snapshot(a), await snapshot(b));
    });
  });
}
