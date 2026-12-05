import 'dart:convert';

/// The calendar window a budget is measured against, as inclusive dates.
/// Weeks start on Monday (ISO 8601); months run from the 1st to the last day.
({DateTime start, DateTime end}) budgetPeriod(String period, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  if (period == 'weekly') {
    // Calendar arithmetic, not 24-hour steps, so a clock change can't move
    // either end off midnight (it dropped a whole Monday in Egypt).
    final start = DateTime(today.year, today.month, today.day - (today.weekday - DateTime.monday));
    return (start: start, end: DateTime(start.year, start.month, start.day + 6));
  }
  return (start: DateTime(today.year, today.month, 1), end: DateTime(today.year, today.month + 1, 0));
}

// ── Limit history (#43) ──────────────────────────────────────────────────

/// One stretch of a budget's past: before the month [to] (its 1st), the
/// limit was [limitFils] a [period]; a null limit means the budget didn't
/// exist yet. Stored oldest first as budgets.limit_history; from the last
/// stretch on, the budget's own limit and period apply.
typedef LimitChange = ({DateTime to, int? limitFils, String period});

/// [text] as a limit history, or null if it isn't one (a sync peer's or a
/// backup's is checked with this before it's written).
List<LimitChange>? parseLimitHistory(Object? text) {
  if (text == null) return const [];
  if (text is! String) return null;
  final Object? list;
  try {
    list = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (list is! List) return null;
  final out = <LimitChange>[];
  for (final e in list) {
    if (e is! Map) return null;
    final to = e['to'], fils = e['limit_fils'], period = e['period'];
    final m = to is String ? RegExp(r'^(\d{4})-(\d{2})$').firstMatch(to) : null;
    final month = m == null ? 0 : int.parse(m[2]!);
    if (month < 1 || month > 12 || (fils != null && (fils is! int || fils < 0)) || (period != 'monthly' && period != 'weekly')) return null;
    out.add((to: DateTime(int.parse(m![1]!), month), limitFils: fils as int?, period: period as String));
  }
  return out;
}

String encodeLimitHistory(List<LimitChange> history) => jsonEncode([
      for (final c in history)
        {'to': '${c.to.year.toString().padLeft(4, '0')}-${c.to.month.toString().padLeft(2, '0')}', 'limit_fils': c.limitFils, 'period': c.period},
    ]);

/// The limit as it was set for [month] (any day of it): the stretch it
/// falls in, else [limitFils] a [period] as they are now.
({int? limitFils, String period}) limitSetFor(List<LimitChange> history, int limitFils, String period, DateTime month) {
  final first = DateTime(month.year, month.month);
  for (final c in history) {
    if (first.isBefore(c.to)) return (limitFils: c.limitFils, period: c.period);
  }
  return (limitFils: limitFils, period: period);
}

/// What a budget allowed in [month], as a monthly amount: a weekly limit
/// counts per day, so 25 a week is 25 × 30 ÷ 7 in a 30-day month. Null
/// before the budget existed.
int? monthlyLimitFor(List<LimitChange> history, int limitFils, String period, DateTime month) {
  final set = limitSetFor(history, limitFils, period, month);
  if (set.limitFils == null) return null;
  if (set.period != 'weekly') return set.limitFils;
  final days = DateTime(month.year, month.month + 1, 0).day;
  return (set.limitFils! * days / 7).round();
}

/// [history] once the limit goes from [oldFils] a [oldPeriod] to a new one
/// in [now]'s month: the old one holds for every month before it. A second
/// change in the same month adds nothing, since the first already says
/// what those months had.
List<LimitChange> recordLimitChange(List<LimitChange> history, {required int oldFils, required String oldPeriod, required DateTime now}) {
  final month = DateTime(now.year, now.month);
  if (history.isNotEmpty && !history.last.to.isBefore(month)) return history;
  return [...history, (to: month, limitFils: oldFils, period: oldPeriod)];
}
