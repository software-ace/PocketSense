import 'dart:convert';

import 'package:pocket_sense/utils/recurring.dart' show addMonths;

/// [json], the demo backup, moved to [now]: every date goes forward by the
/// same whole number of months (each keeps its day, or its month's last if
/// shorter, so the rent stays on the 1st), until the last entry's month is
/// [now]'s; then entries and transfers that land after [now]'s day are left
/// out. The screenshots' "this month" then has data whenever they're taken.
String demoMovedTo(String json, DateTime now) {
  final doc = jsonDecode(json) as Map<String, dynamic>;
  final tables = doc['tables'] as Map<String, dynamic>;
  final entries = (tables['transactions'] as List).cast<Map<String, dynamic>>();
  final last = entries.map((e) => DateTime.parse(e['date'] as String)).reduce((a, b) => a.isAfter(b) ? a : b);
  final months = (now.year - last.year) * 12 + now.month - last.month;
  if (months <= 0) return json;

  String day(String iso) {
    final d = addMonths(DateTime.parse(iso), months);
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  // The time of day kept, the day moved with its date.
  String stamp(String iso) {
    final t = DateTime.parse(iso);
    final d = addMonths(t, months);
    return (t.isUtc ? DateTime.utc : DateTime.new)(d.year, d.month, d.day, t.hour, t.minute, t.second, t.millisecond).toIso8601String();
  }

  const columns = {
    'transactions': ['date'],
    'transfers': ['date'],
    'recurring_expenses': ['anchor_date'],
    'loans': ['due_date'],
    'circles': ['start_date'],
  };
  for (final MapEntry(key: table, value: cols) in columns.entries) {
    for (final row in (tables[table] as List? ?? const []).cast<Map<String, dynamic>>()) {
      for (final c in cols) {
        if (row[c] is String) row[c] = day(row[c] as String);
      }
      if (row['created_at'] is String) row['created_at'] = stamp(row['created_at'] as String);
    }
  }
  final today = DateTime(now.year, now.month, now.day);
  for (final table in ['transactions', 'transfers']) {
    (tables[table] as List?)?.removeWhere((r) => DateTime.parse((r as Map)['date'] as String).isAfter(today));
  }
  return jsonEncode(doc);
}
