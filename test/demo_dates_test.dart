import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../integration_test/demo_dates.dart';

// The screenshots move the demo backup to the day they're taken.
void main() {
  Map<String, dynamic> moved(Map<String, dynamic> doc, DateTime now) => jsonDecode(demoMovedTo(jsonEncode(doc), now)) as Map<String, dynamic>;

  test('by whole months, days kept (a month end clamped), and what lands after today left out', () {
    final doc = {
      'tables': {
        'transactions': [
          {'date': '2026-10-01', 'created_at': '2026-10-01T09:30:00.000Z'},
          {'date': '2026-10-26'},
          {'date': '2026-08-31'},
        ],
        'transfers': [{'date': '2026-10-20'}],
        'recurring_expenses': [{'anchor_date': '2025-11-25'}],
        'loans': [{'due_date': '2026-12-15'}, {'due_date': null}],
        'circles': [{'start_date': '2026-01-05'}],
      },
    };
    final out = moved(doc, DateTime(2026, 12, 18, 10))['tables'] as Map<String, dynamic>;
    expect([for (final t in out['transactions'] as List) t['date']], ['2026-12-01', '2026-10-31'], reason: 'Dec 26 is after the 18th');
    expect((out['transactions'] as List).first['created_at'], '2026-12-01T09:30:00.000Z', reason: 'still UTC');
    expect((out['transfers'] as List), isEmpty, reason: 'Dec 20');
    expect((out['recurring_expenses'] as List).single['anchor_date'], '2026-01-25');
    expect([for (final l in out['loans'] as List) l['due_date']], ['2027-02-15', null]);
    expect((out['circles'] as List).single['start_date'], '2026-03-05');
  });

  test('already current: unchanged', () {
    final json = jsonEncode({'tables': {'transactions': [{'date': '2026-12-01'}]}});
    expect(demoMovedTo(json, DateTime(2026, 12, 18)), json);
  });

  test("the real demo file moves and still has this month's entries", () {
    final now = DateTime.now();
    final out = jsonDecode(demoMovedTo(File('docs/demo-backup.json').readAsStringSync(), now)) as Map<String, dynamic>;
    final dates = [for (final t in (out['tables'] as Map)['transactions'] as List) DateTime.parse(t['date'] as String)];
    expect(dates.every((d) => !d.isAfter(now)), isTrue);
    expect(dates.any((d) => d.year == now.year && d.month == now.month), now.day >= 2 ? isTrue : anything);
  });
}
