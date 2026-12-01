import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../data/repo.dart';

/// #39: adds recurring items' due occurrences to Activity while the app is
/// up. It runs at start, when the app comes back, after any change (a sync
/// may bring items) and every minute, so an occurrence is in within a
/// minute of its time; one that fell due while the app wasn't running (the
/// phone off) goes in on the next start, dated its own day.
abstract final class RecurringAutoPost {
  static LocalStore? _store;
  static Timer? _timer;
  static String Function(String description)? _describe;
  static bool _busy = false;
  static bool _again = false;

  /// [describe] names an entry from its item, in the UI's language.
  static Future<void> start(String Function(String description) describe) async {
    _describe = describe;
    if (_store != null) return;
    _store = await LocalStore.instance();
    _store!.changes.addListener(run);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => run());
    await run();
  }

  static void stop() {
    _store?.changes.removeListener(run);
    _store = null;
    _timer?.cancel();
    _timer = null;
  }

  /// One run at a time; a call during one runs again after it.
  static Future<void> run() async {
    final describe = _describe;
    if (_store == null || describe == null) return;
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      do {
        _again = false;
        await FinanceRepo().postDueRecurring(describe: describe);
      } while (_again && _store != null);
    } catch (e, st) {
      debugPrint('Recurring auto-post failed: $e\n$st');
    } finally {
      _busy = false;
    }
  }
}
