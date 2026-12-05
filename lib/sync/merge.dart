import 'package:sqflite_sqlcipher/sqflite.dart' as sq;

import '../data/local_store.dart';
import '../utils/budget_period.dart' show encodeLimitHistory, parseLimitHistory, recordLimitChange;

/// Changes from a peer that don't hold together. Nothing was applied.
class SyncDataException implements Exception {
  SyncDataException(this.detail);
  final String detail;

  @override
  String toString() => 'SyncDataException($detail)';
}

/// What sync sends between devices, and how it's merged in. Rows travel
/// with their uid instead of the local integer id, and with the uids of the
/// rows they point at (category_uid, loan_uid, circle_uid, account_uid and a transfer's
/// from_ and to_account_uid; a budget's category_uids list) instead of local ids. Each row is
/// last-writer-wins by its hlc.
///
/// ponytail: last-writer-wins per row, not per field: two devices editing
/// different fields of the same entry while apart keep only the later edit.
/// Merge per field if that ever bites.
class Merge {
  Merge._();

  static const _children = ['transactions', 'budgets', 'recurring_expenses'];

  /// Every row and tombstone this device stamped after [since], and the seq
  /// they go up to. One snapshot, so nothing written meanwhile is skipped.
  /// ponytail: one payload, no paging; a few MB for years of entries. Page
  /// by table if it ever gets near the request size limit.
  static Future<Map<String, Object?>> changesSince(LocalStore store, int since) => store.db.transaction((txn) async {
        final catUid = {for (final r in await txn.query('categories', columns: ['id', 'uid'])) r['id']: r['uid']};
        final loanUid = {for (final r in await txn.query('loans', columns: ['id', 'uid'])) r['id']: r['uid']};
        final circleUid = {for (final r in await txn.query('circles', columns: ['id', 'uid'])) r['id']: r['uid']};
        final accountUid = {for (final r in await txn.query('accounts', columns: ['id', 'uid'])) r['id']: r['uid']};
        final tables = <String, Object>{};
        for (final t in LocalStore.syncedTables) {
          tables[t] = [
            for (final r in await txn.query(t, where: 'seq > ?', whereArgs: [since]))
              {
                for (final e in r.entries)
                  if (!_localColumns.contains(e.key)) e.key: e.value,
                if (r.containsKey('category_id')) 'category_uid': catUid[r['category_id']],
                if (r.containsKey('parent_id')) 'parent_uid': catUid[r['parent_id']],
                if (r.containsKey('loan_id')) 'loan_uid': loanUid[r['loan_id']],
                if (r.containsKey('circle_id')) 'circle_uid': circleUid[r['circle_id']],
                // None: written by an older app, filled in on arrival.
                if (r['category_ids'] != null) 'category_uids': [for (final id in LocalStore.decodeIds(r['category_ids'])) ?catUid[id]],
                for (final c in _accountColumns)
                  if (r.containsKey(c)) '${c.substring(0, c.length - 3)}_uid': accountUid[r[c]],
              },
          ];
        }
        final tombstones = await txn.query('tombstones', columns: ['tbl', 'uid', 'hlc'], where: 'seq > ?', whereArgs: [since]);
        final union = [for (final t in [...LocalStore.syncedTables, 'tombstones']) 'SELECT seq FROM $t'].join(' UNION ALL ');
        final top = (await txn.rawQuery('SELECT max(seq) AS s FROM ($union)')).first['s'] as int? ?? 0;
        return {'tables': tables, 'tombstones': tombstones, 'up_to': top > since ? top : since};
      });

  // Meaningful on this device only; the uid columns above stand in for them.
  static const _localColumns = {'id', 'seq', 'category_id', 'category_ids', 'parent_id', 'loan_id', 'circle_id', ..._accountColumns};

  // Columns that point at an account, sent as <name>_uid (account_uid…).
  static const _accountColumns = {'account_id', 'from_account_id', 'to_account_id'};
  static const _uidColumns = {'category_uid', 'parent_uid', 'loan_uid', 'circle_uid', 'account_uid', 'from_account_uid', 'to_account_uid'};

  // Columns that must be present (and not null) in every row from a peer.
  static const _required = {
    'categories': ['name', 'type', 'color'],
    'merchants': ['name'],
    'loans': ['direction', 'person'],
    'circles': ['name', 'contribution_fils', 'rounds', 'frequency', 'start_date', 'payout_round'],
    'transactions': ['amount_fils', 'type', 'date', 'description'],
    'budgets': ['category_uid', 'limit_fils'],
    'recurring_expenses': ['description', 'amount_fils', 'frequency', 'anchor_date'],
    'accounts': ['name', 'kind'],
    'transfers': ['amount_fils', 'date', 'from_account_uid', 'to_account_uid'],
  };
  static const _intColumns = {
    'amount_fils', 'limit_fils', 'active', 'due_time', 'reminder_days', 'opening_fils', 'closed', //
    'contribution_fils', 'rounds', 'payout_round', 'auto_post',
  };
  static const _dateColumns = {'date', 'anchor_date', 'due_date', 'start_date'};

  static bool _isUid(Object? v) => v is String && v.isNotEmpty && v.length <= 64;
  static bool _isHlc(Object? v) => v is String && LocalStore.hlcPattern.hasMatch(v);

  /// Checks every row before anything is written. A paired device is
  /// trusted, but a bug or a newer app on it mustn't break this database.
  static Future<({Map<String, List<Map<String, Object?>>> rows, List<Map<String, Object?>> tombstones})> _validate(
      LocalStore store, Object? changes) async {
    if (changes is! Map || changes['tables'] is! Map || changes['tombstones'] is! List) throw SyncDataException('shape');
    final rows = <String, List<Map<String, Object?>>>{};
    for (final t in LocalStore.syncedTables) {
      final list = (changes['tables'] as Map)[t] ?? const [];
      if (list is! List) throw SyncDataException(t);
      // Only known columns: a newer app's extra fields are dropped.
      final columns = {
        for (final c in await store.db.rawQuery('PRAGMA table_info($t)')) c['name'] as String,
        ..._uidColumns,
      }..removeAll(_localColumns);
      rows[t] = [
        for (final r in list)
          () {
            if (r is! Map || !_isUid(r['uid']) || !_isHlc(r['hlc'])) throw SyncDataException('$t: uid or hlc');
            for (final c in _required[t]!) {
              if (r[c] == null) throw SyncDataException('$t: missing $c');
            }
            for (final c in _intColumns) {
              if (r[c] != null && r[c] is! int) throw SyncDataException('$t: $c');
            }
            for (final c in _dateColumns) {
              if (r[c] != null && DateTime.tryParse('${r[c]}') == null) throw SyncDataException('$t: $c');
            }
            final type = r['type'];
            if (type != null && type != 'income' && type != 'expense') throw SyncDataException('$t: type');
            final direction = r['direction'];
            if (direction != null && direction != 'lent' && direction != 'borrowed') throw SyncDataException('$t: direction');
            for (final c in _uidColumns) {
              if (r[c] != null && !_isUid(r[c])) throw SyncDataException('$t: $c');
            }
            final list = r['category_uids'];
            if (list != null && (list is! List || !list.every(_isUid))) throw SyncDataException('$t: category_uids');
            if (r['name'] != null && r['name'] is! String) throw SyncDataException('$t: name');
            if (parseLimitHistory(r['limit_history']) == null) throw SyncDataException('$t: limit_history');
            return {
              for (final e in r.entries) if (columns.contains(e.key)) e.key as String: e.value,
              if (t == 'budgets' && list != null) 'category_uids': list,
            };
          }(),
      ];
    }
    final tombstones = [
      for (final tb in changes['tombstones'] as List)
        if (tb is Map && LocalStore.syncedTables.contains(tb['tbl']) && _isUid(tb['uid']) && _isHlc(tb['hlc']))
          {'tbl': tb['tbl'], 'uid': tb['uid'], 'hlc': tb['hlc']}
        else
          throw SyncDataException('tombstone'),
    ];
    return (rows: rows, tombstones: tombstones);
  }

  /// The local category ids a budget [row] from a peer covers. [local] is
  /// this device's copy, if any. Missing ones (deleted here) are dropped
  /// and make it [fresh], as does one merged into another by a name clash.
  /// A row from a phone on 2.7.0 has no list, only its one category: it
  /// keeps the list here if that has the category, else is [legacy] (the
  /// category and its subcategories, filled in later).
  static Future<({List<int> ids, bool fresh, bool legacy})> _budgetCategories(Map<String, Object?> row, Map<String, Object?>? local,
      Future<int?> Function(String?) categoryId, Map<String, String> alias) async {
    final list = row['category_uids'];
    if (list is List) {
      final ids = <int>[];
      var fresh = false;
      for (final u in list.cast<String>()) {
        final id = await categoryId(u);
        if (id == null || alias.containsKey(u)) fresh = true;
        if (id != null && !ids.contains(id)) ids.add(id);
      }
      return (ids: ids, fresh: fresh, legacy: false);
    }
    final catUid = row['category_uid'] as String?;
    final id = await categoryId(catUid);
    if (id == null) return (ids: const <int>[], fresh: true, legacy: false);
    final here = LocalStore.decodeIds(local?['category_ids']);
    if (here.contains(id)) return (ids: [id, ...here.where((i) => i != id)], fresh: alias.containsKey(catUid), legacy: false);
    return (ids: [id], fresh: alias.containsKey(catUid), legacy: true);
  }

  /// Merges a peer's [changes] in, in one transaction. Returns how many rows
  /// changed here; a change already seen counts zero, so echoes die out.
  static Future<int> apply(LocalStore store, Object? changes) async {
    final v = await _validate(store, changes);
    for (final r in [...v.rows.values.expand((l) => l), ...v.tombstones]) {
      store.observeHlc(r['hlc'] as String);
    }
    var changed = 0;
    await store.db.transaction((txn) async {
      Future<String> newest(String table, String uid) async {
        final row = (await txn.query(table, columns: ['hlc'], where: 'uid = ?', whereArgs: [uid])).firstOrNull;
        final tomb = (await txn.query('tombstones', columns: ['hlc'], where: 'tbl = ? AND uid = ?', whereArgs: [table, uid])).firstOrNull;
        final a = row?['hlc'] as String? ?? '', b = tomb?['hlc'] as String? ?? '';
        return a.compareTo(b) > 0 ? a : b;
      }

      Future<void> tombstone(String table, String uid, Map<String, Object> stamp) => txn.insert(
          'tombstones', {'tbl': table, 'uid': uid, ...stamp}, conflictAlgorithm: sq.ConflictAlgorithm.replace);

      // Moves every child of category [from] to [to], as a fresh local edit,
      // so the move reaches peers that still point at [from].
      Future<void> repoint(int from, int to) async {
        for (final t in _children) {
          await txn.update(t, {'category_id': to, ...store.stamp()}, where: 'category_id = ?', whereArgs: [from]);
        }
        await txn.update('categories', {'parent_id': to, ...store.stamp()}, where: 'parent_id = ?', whereArgs: [from]);
        for (final b in await txn.query('budgets', columns: ['id', 'category_ids'])) {
          final ids = LocalStore.decodeIds(b['category_ids']);
          if (!ids.contains(from)) continue;
          final moved = {for (final i in ids) i == from ? to : i}.toList();
          await txn.update('budgets', {'category_ids': LocalStore.encodeIds(moved), 'category_id': moved.first, ...store.stamp()},
              where: 'id = ?', whereArgs: [b['id']]);
        }
      }

      // Category uid → the uid it was merged into by a name clash in this
      // batch, so the loser's children in the batch follow it. A uid, not a
      // local id: the winner may itself be merged on by a later row.
      final alias = <String, String>{};

      Future<int?> categoryId(String? uid) async {
        for (var hops = 0; uid != null && alias.containsKey(uid) && hops < 100; hops++) {
          uid = alias[uid];
        }
        if (uid == null) return null;
        return (await txn.query('categories', columns: ['id'], where: 'uid = ?', whereArgs: [uid])).firstOrNull?['id'] as int?;
      }

      Future<int?> accountId(String? uid) async =>
          uid == null ? null : (await txn.query('accounts', columns: ['id'], where: 'uid = ?', whereArgs: [uid])).firstOrNull?['id'] as int?;

      // Where rows go when their account is gone: Cash, else the first open
      // account, else any, other than [except].
      Future<int?> fallbackAccount(int? except) async {
        final rows = await txn.query('accounts',
            columns: ['id', 'uid'], where: except == null ? null : 'id != ?', whereArgs: except == null ? null : [except], orderBy: 'closed, id');
        return (rows.where((a) => a['uid'] == LocalStore.cashUid).firstOrNull ?? rows.firstOrNull)?['id'] as int?;
      }

      // Rows go first, then tombstones (except a category's, when one with
      // its name arrives: see below). Uncategorizing a deleted category's
      // entries is then a fresh change only for entries this batch didn't
      // already bring a newer version of.
      final incomingRows = {for (final r in v.rows.values.expand((l) => l)) r['uid'] as String: r['hlc'] as String};
      Future<bool> applyTombstone(String table, String uid, String hlc) async {
        if ((await newest(table, uid)).compareTo(hlc) >= 0) return false;
        final id = (await txn.query(table, columns: ['id'], where: 'uid = ?', whereArgs: [uid])).firstOrNull?['id'] as int?;
        if (id != null) {
          if (table == 'categories') await store.releaseCategory(txn, id, incoming: incomingRows);
          // The device that deleted it already moved its rows and opening
          // balance; this catches entries added here since.
          if (table == 'accounts') {
            final into = await fallbackAccount(id);
            if (into != null) await store.moveAccountIn(txn, id, into, addOpening: false);
          }
          await txn.delete(table, where: 'id = ?', whereArgs: [id]);
        }
        await tombstone(table, uid, {'hlc': hlc, 'seq': store.nextSeq()});
        changed++;
        return true;
      }

      final incomingTombstones = {for (final tb in v.tombstones) '${tb['tbl']}/${tb['uid']}': tb['hlc'] as String};

      // Category uid → its parent's uid, for the categories this batch
      // wrote: linked once they're all in, since a subcategory can come
      // before its parent (rows go in id order, a move doesn't change it).
      final parents = <String, String?>{};

      for (final t in LocalStore.syncedTables) {
        for (final r in v.rows[t]!) {
          final uid = r['uid'] as String;
          if ((await newest(t, uid)).compareTo(r['hlc'] as String) >= 0) continue;
          final values = {
            for (final e in r.entries)
              if (!_uidColumns.contains(e.key) && e.key != 'category_uids') e.key: e.value,
            'seq': store.nextSeq(),
          };
          // Accounts by uid. One deleted here meanwhile: the fallback
          // account, as a fresh change so every device agrees.
          for (final c in _accountColumns) {
            final key = '${c.substring(0, c.length - 3)}_uid';
            if (!r.containsKey(key)) continue;
            final aUid = r[key] as String?;
            var id = await accountId(aUid);
            if (id == null) {
              id = await fallbackAccount(null);
              values.addAll(store.stamp());
            }
            values[c] = id;
          }
          // Both ends of a transfer landed on one account: it can't be one.
          if (t == 'transfers' && values['from_account_id'] == values['to_account_id']) {
            final local = (await txn.query(t, columns: ['id'], where: 'uid = ?', whereArgs: [uid])).firstOrNull?['id'] as int?;
            if (local != null) await txn.delete(t, where: 'id = ?', whereArgs: [local]);
            await tombstone(t, uid, store.stamp());
            changed++;
            continue;
          }
          if (t == 'budgets') {
            final local = (await txn.query(t, columns: ['category_ids'], where: 'uid = ?', whereArgs: [uid])).firstOrNull;
            final picked = await _budgetCategories(r, local, categoryId, alias);
            // Every one of its categories was deleted here: as on delete,
            // the budget goes, as a fresh change.
            if (picked.ids.isEmpty) {
              await txn.delete(t, where: 'uid = ?', whereArgs: [uid]);
              await tombstone(t, uid, store.stamp());
              changed++;
              continue;
            }
            values['category_id'] = picked.ids.first;
            // null: [LocalStore.fillBudgetCategoriesIn] fills it in below.
            values['category_ids'] = picked.legacy ? null : LocalStore.encodeIds(picked.ids);
            // Some were deleted or merged here: a fresh change, so the
            // devices that still list them agree.
            if (picked.fresh) values.addAll(store.stamp());
          } else if (r.containsKey('category_uid')) {
            final catUid = r['category_uid'] as String?;
            final cid = await categoryId(catUid);
            // Its category was deleted here. As on delete, an entry or
            // recurring item is uncategorized, as a fresh change, so the
            // devices that still have the category agree.
            // shortcut: a deleted subcategory's late entries are uncategorized, not moved to its
            // parent (the tombstone doesn't say which); put the parent uid in the tombstone if that matters.
            if (cid == null && catUid != null) values.addAll(store.stamp());
            values['category_id'] = cid;
            // Moved to the category that won a clash: a fresh edit, so it
            // overrides the copy the sender is about to uncategorize.
            if (alias.containsKey(catUid)) values.addAll(store.stamp());
          }
          // Its loan or circle was deleted here: the entry keeps its money
          // and loses the link, as a fresh change so every device agrees.
          for (final (parent, column) in const [('loans', 'loan'), ('circles', 'circle')]) {
            if (!r.containsKey('${column}_uid')) continue;
            final pUid = r['${column}_uid'] as String?;
            final pid = pUid == null
                ? null
                : (await txn.query(parent, columns: ['id'], where: 'uid = ?', whereArgs: [pUid])).firstOrNull?['id'] as int?;
            if (pid == null && pUid != null) values.addAll(store.stamp());
            values['${column}_id'] = pid;
          }
          final local = (await txn.query(t, columns: ['id'], where: 'uid = ?', whereArgs: [uid])).firstOrNull?['id'] as int?;
          // #43: a limit changed on a device without limit_history (2.8)
          // is recorded here, as one made here is, so the months before
          // keep the limit they had. Not stamped, as with auto_from below.
          if (t == 'budgets' && local != null && !r.containsKey('limit_history')) {
            final old = (await txn.query(t, columns: ['limit_fils', 'period', 'limit_history'], where: 'id = ?', whereArgs: [local])).single;
            final period = r['period'] as String? ?? old['period'] as String? ?? 'monthly';
            if (old['limit_fils'] != r['limit_fils'] || old['period'] != period) {
              values['limit_history'] = encodeLimitHistory(recordLimitChange(parseLimitHistory(old['limit_history']) ?? const [],
                  oldFils: old['limit_fils'] as int, oldPeriod: old['period'] as String? ?? 'monthly', now: DateTime.now()));
            }
          }
          // #39: a new schedule from a device without auto_from (2.7.0)
          // restarts automatic adding here, as one made here does, so the
          // old schedule's dates aren't added on top of the new one's.
          if (t == 'recurring_expenses' && local != null && !r.containsKey('auto_from')) {
            final old = (await txn.query(t, columns: ['frequency', 'anchor_date', 'due_time'], where: 'id = ?', whereArgs: [local])).single;
            if (['frequency', 'anchor_date', 'due_time'].any((c) => r.containsKey(c) && old[c] != r[c])) {
              values['auto_from'] = LocalStore.localStamp(DateTime.now());
            }
          }
          await txn.delete('tombstones', where: 'tbl = ? AND uid = ?', whereArgs: [t, uid]);
          changed++;

          if (t == 'categories') {
            // Names are unique here. Two devices that each made "Coffee" have
            // two uids for one name: both keep the lower uid, so they agree.
            var other = (await txn.query('categories',
                    columns: ['id', 'uid'], where: 'name = ? AND uid != ?', whereArgs: [r['name'], uid]))
                .firstOrNull;
            // Deleted in this same batch, then re-created under its name: no clash.
            final deleted = incomingTombstones['categories/${other?['uid']}'];
            if (other != null && deleted != null && await applyTombstone('categories', other['uid'] as String, deleted)) {
              other = null;
            }
            if (other != null) {
              final otherId = other['id'] as int, otherUid = other['uid'] as String;
              if (uid.compareTo(otherUid) > 0) {
                // Ours wins: the incoming one is merged into it.
                if (local != null) {
                  await repoint(local, otherId);
                  await txn.delete('categories', where: 'id = ?', whereArgs: [local]);
                }
                await tombstone(t, uid, store.stamp());
                alias[uid] = otherUid;
                continue;
              }
              // Theirs wins: ours is merged into it.
              await tombstone(t, otherUid, store.stamp());
              alias[otherUid] = uid;
              if (local != null) {
                await repoint(otherId, local);
                await txn.delete('categories', where: 'id = ?', whereArgs: [otherId]);
              } else {
                // Take over our row, so its children follow without moving,
                // then restamp them so peers learn their category's new uid.
                await txn.update('categories', values, where: 'id = ?', whereArgs: [otherId]);
                await repoint(otherId, otherId);
                parents[uid] = r['parent_uid'] as String?;
                continue;
              }
            }
          }
          if (t == 'merchants') {
            // Names are unique here too. Two devices that each typed the same
            // merchant have two uids for one name: both keep the lower uid,
            // so they agree. Merchants have no children, so the loser just
            // dies; past transactions keep their text either way.
            var other = (await txn.query('merchants',
                    columns: ['id', 'uid'], where: 'name = ? AND uid != ?', whereArgs: [r['name'], uid]))
                .firstOrNull;
            // Deleted in this same batch, then re-created under its name: no clash.
            final deleted = incomingTombstones['merchants/${other?['uid']}'];
            if (other != null && deleted != null && await applyTombstone('merchants', other['uid'] as String, deleted)) {
              other = null;
            }
            if (other != null) {
              final otherUid = other['uid'] as String;
              if (uid.compareTo(otherUid) > 0) {
                // Ours wins: the incoming one is merged into it.
                if (local != null) await txn.delete('merchants', where: 'id = ?', whereArgs: [local]);
                await tombstone(t, uid, store.stamp());
                continue;
              }
              // Theirs wins: ours is merged into it.
              await tombstone(t, otherUid, store.stamp());
              await txn.delete('merchants', where: 'id = ?', whereArgs: [other['id'] as int]);
            }
          }
          if (local != null) {
            await txn.update(t, values, where: 'id = ?', whereArgs: [local]);
          } else {
            await txn.insert(t, values);
          }
          if (t == 'categories') parents[uid] = r['parent_uid'] as String?;
        }
        if (t == 'categories') {
          for (final MapEntry(key: uid, value: parentUid) in parents.entries) {
            final pid = await categoryId(parentUid);
            // Its parent was deleted here (top-level now), or merged into the
            // one that won a name clash: a fresh change, as for entries, so
            // the sender's release of the old parent doesn't undo it.
            final fresh = parentUid != null && (pid == null || alias.containsKey(parentUid));
            await txn.update('categories', {'parent_id': pid, if (fresh) ...store.stamp()}, where: 'uid = ?', whereArgs: [uid]);
          }
        }
      }

      for (final tb in v.tombstones) {
        await applyTombstone(tb['tbl'] as String, tb['uid'] as String, tb['hlc'] as String);
      }
      // Edits from two devices can each be sound and still make a cycle or
      // a third level together.
      changed += await store.normalizeCategoriesIn(txn);
      // Budgets from a phone on 2.7.0 get its subcategories, as there.
      await LocalStore.fillBudgetCategoriesIn(txn);
    });
    if (changed > 0) store.notifyChanged();
    return changed;
  }
}
