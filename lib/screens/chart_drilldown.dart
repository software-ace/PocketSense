import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../data/repo.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../settings/app_settings.dart';
import '../settings/app_style.dart';
import '../utils/format.dart';
import '../widgets/data_aware.dart';
import '../widgets/swipe_delete_background.dart';
import 'transactions_screen.dart' show confirmDeleteTransaction, editTransaction;

// #37: tap a slice of a Home pie (or its legend row) to see the entries
// behind it for the pie's month, largest first.

/// The Home pies that open into their entries, and (#43) a budget's.
enum PieKind { category, merchant, totals, budget }

/// One slice of a Home pie. [key] says which entries it holds: the
/// top-level category's id (null: uncategorized), a
/// [FinanceRepo.merchantKey] ('' : no merchant) or [otherMerchants], or
/// 'income' / 'expense'.
class PieSlice {
  const PieSlice({required this.key, required this.label, required this.fils, required this.color, this.members, this.categoryIds, this.limitText});
  final Object? key;
  final String label;
  final int fils;
  final Color color;

  /// The merchant keys in [otherMerchants].
  final Set<String>? members;

  /// A budget's: the categories it counts, each only its own entries.
  final Set<int>? categoryIds;

  /// A budget's limit for the time shown, as said on Home; null: it had
  /// none then.
  final String? limitText;

  static const otherMerchants = '\u0000other';
}

const _gray = Color(0xFF9CA3AF);
const _merchantColors = [Color(0xFF4F46E5), Color(0xFF0EA5E9), Color(0xFF10B981), Color(0xFFF59E0B), Color(0xFFEC4899)];

/// By Category: every top-level category with spending.
List<PieSlice> categorySlices(List<({int? id, String? label, int fils, String? color})> rows, AppLocalizations l) => [
  for (final c in rows) PieSlice(key: c.id, label: c.label ?? l.uncategorized, fils: c.fils, color: parseHex(c.color) ?? _gray),
];

/// By Merchant: the top 5, and everyone else as one slice, since a pie
/// can't show dozens.
List<PieSlice> merchantSlices(List<({String key, String? label, int fils})> rows, AppLocalizations l) {
  final rest = rows.skip(5).toList();
  return [
    for (final (i, m) in rows.take(5).indexed)
      PieSlice(key: m.key, label: m.label ?? l.noMerchant, fils: m.fils, color: m.label == null ? _gray : _merchantColors[i]),
    if (rest.isNotEmpty)
      PieSlice(
        key: PieSlice.otherMerchants,
        label: l.otherMerchants,
        fils: rest.fold(0, (a, m) => a + m.fils),
        color: const Color(0xFF6B7280),
        members: {for (final m in rest) m.key},
      ),
  ];
}

/// Monthly Income vs Spending: both, even at zero (the legend lists them).
List<PieSlice> totalsSlices(({int income, int expense}) totals, AppLocalizations l, ThemeData theme) => [
  PieSlice(key: 'income', label: l.income, fils: totals.income, color: theme.income),
  PieSlice(key: 'expense', label: l.expense, fils: totals.expense, color: theme.expense),
];

/// Opens the entries behind [slice] of a [kind] pie between [from] and
/// [to]; without a [slice], every slice ranked by amount, to pick one. A
/// sheet on a phone, a dialog on the desktop. [period] names the time
/// shown, for one that isn't a month ("This week · …").
Future<void> showPieDrilldown(
  BuildContext context, {
  required PieKind kind,
  required DateTime from,
  required DateTime to,
  PieSlice? slice,
  String? period,
  required bool desktop,
}) {
  if (desktop) {
    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 520,
          height: 640,
          child: _Drilldown(kind: kind, from: from, to: to, slice: slice, period: period),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    // Half the screen to start; scrolling the list or dragging fills it.
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.56,
      minChildSize: 0.3,
      maxChildSize: 1,
      snap: true,
      snapSizes: const [0.56],
      builder: (_, controller) => _Drilldown(kind: kind, from: from, to: to, slice: slice, period: period, controller: controller),
    ),
  );
}

class _Drilldown extends StatefulWidget {
  const _Drilldown({required this.kind, required this.from, required this.to, this.slice, this.period, this.controller});
  final PieKind kind;
  final DateTime from, to;
  final PieSlice? slice;
  final String? period;

  /// The sheet's, so scrolling the list grows it first; null in a dialog.
  final ScrollController? controller;

  @override
  State<_Drilldown> createState() => _DrilldownState();
}

class _DrilldownState extends State<_Drilldown> with DataAware {
  final _repo = FinanceRepo();
  // Snackbars show in the sheet: the Home one is behind it.
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  BuildContext? _inner;

  static const _all = Object();

  bool _loading = true;
  List<PieSlice> _slices = [];
  List<Transaction> _txs = []; // everything in the month, of either type
  Map<int, Category> _cats = {};

  late bool _listing = widget.slice == null;
  late Object? _key = widget.slice?.key;
  bool _fromList = false;
  Object? _chip = _all;

  @override
  void onDataChanged() => _load();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final l = context.l10n;
    final theme = Theme.of(context);
    final (from, to) = (widget.from, widget.to);
    final cats = await _repo.categories();
    final slices = switch (widget.kind) {
      PieKind.category => categorySlices(await _repo.spendingByCategory(from, to), l),
      PieKind.merchant => merchantSlices(await _repo.spendingByMerchant(from, to), l),
      PieKind.totals => totalsSlices(await _repo.totals(from, to), l, theme),
      PieKind.budget => [widget.slice!],
    };
    final txs = await _repo.transactions(from: from, to: to, limit: 1 << 30);
    if (!mounted) return;
    setState(() {
      _cats = {for (final c in cats) c.id: c};
      _slices = [
        // A budget's stays open with no entries: it says so.
        for (final s in slices)
          if (s.fils > 0 || widget.kind == PieKind.budget) s,
      ];
      _txs = txs;
      _loading = false;
    });
    // Its last entry was deleted or moved: back to the list it came from,
    // or closed.
    if (!_listing && _slice == null) {
      if (_fromList) {
        setState(() => _listing = true);
      } else {
        Navigator.of(context).maybePop();
      }
    }
  }

  PieSlice? get _slice => _slices.where((s) => s.key == _key).firstOrNull;

  int? _top(int? categoryId) {
    final c = _cats[categoryId];
    return c == null ? null : (_cats[c.parentId]?.id ?? c.id);
  }

  bool _inSlice(Transaction t, PieSlice s) => switch (widget.kind) {
    PieKind.category => t.type == 'expense' && _top(t.categoryId) == s.key,
    PieKind.merchant => t.type == 'expense' && (s.members?.contains(FinanceRepo.merchantKey(t.merchant)) ?? FinanceRepo.merchantKey(t.merchant) == s.key),
    PieKind.totals => t.type == s.key,
    PieKind.budget => t.type == 'expense' && s.categoryIds!.contains(t.categoryId),
  };

  // A category's chips are its subcategories; every other slice's, the
  // top-level categories.
  bool get _bySubcategory => widget.kind == PieKind.category;

  // A budget's chips are its own categories: each counts only itself.
  Object? _chipKey(int? categoryId) => widget.kind == PieKind.budget
      ? categoryId
      : _bySubcategory
          ? (_cats.containsKey(categoryId) ? categoryId : null)
          : _top(categoryId);

  /// One level down, where the list is short: a category's subcategories
  /// (with "Food, no subcategory" for its own entries, when it has some),
  /// or the categories of a merchant or of Income or Expense. None for
  /// "Other" merchants, which can hold dozens: each row names its merchant.
  List<({Object? key, String label, int fils})> _chips(PieSlice s, List<Transaction> entries) {
    if (s.key == PieSlice.otherMerchants) return const [];
    if (_bySubcategory && (s.key == null || !_cats.values.any((c) => c.parentId == s.key))) return const [];
    final sums = <Object?, int>{};
    for (final t in entries) {
      final k = _chipKey(t.categoryId);
      sums[k] = (sums[k] ?? 0) + t.amountFils;
    }
    if (sums.length < 2) return const [];
    final l = context.l10n;
    String name(Object? id) => _cats[id]?.name ?? l.uncategorized;
    return [
      for (final MapEntry(:key, :value) in sums.entries)
        (key: key, label: _bySubcategory && key == s.key ? l.drillNoSubcategory(name(key)) : name(key), fils: value),
    ]..sort((a, b) => b.fils.compareTo(a.fils));
  }

  bool _chipShows(int? categoryId) => identical(_chip, _all) || _chipKey(categoryId) == _chip;

  void _open(PieSlice s) => setState(() {
    _listing = false;
    _fromList = true;
    _key = s.key;
    _chip = _all;
  });

  void _backToList() => setState(() => _listing = true);

  void _say(String message) => _messenger.currentState?.showSnackBar(SnackBar(content: Text(message)));

  Future<void> _edit(Transaction t) async {
    final l = context.l10n;
    final saved = await editTransaction(_inner ?? context, t);
    if (saved == null || !mounted || saved.categoryId == t.categoryId) return;
    // Moved somewhere this list doesn't show: say where it went.
    final stays = switch (widget.kind) {
          PieKind.category => _top(saved.categoryId) == _key,
          PieKind.budget => _slice?.categoryIds?.contains(saved.categoryId) ?? false,
          _ => true,
        } &&
        _chipShows(saved.categoryId);
    if (!stays) _say(l.drillMovedTo(_cats[saved.categoryId]?.name ?? l.uncategorized));
  }

  Future<void> _delete(Transaction t) async {
    final l = context.l10n;
    try {
      await _repo.deleteTransaction(t.id);
    } catch (e) {
      if (!mounted) return;
      _say(l.deleteFailed('$e'));
      await _load(); // brings back a row a swipe took away
    }
  }

  @override
  Widget build(BuildContext context) {
    final desktop = widget.controller == null;
    final slice = _slice;
    final Widget body;
    if (_loading) {
      body = CustomScrollView(
        controller: widget.controller,
        slivers: const [SliverFillRemaining(child: Center(child: CircularProgressIndicator()))],
      );
    } else if (_listing || slice == null) {
      body = _list(desktop);
    } else {
      body = _entries(slice, desktop);
    }
    return PopScope(
      // Back from a slice opened from the list goes to the list.
      canPop: _listing || !_fromList,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToList();
      },
      child: ScaffoldMessenger(
        key: _messenger,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Builder(
            builder: (inner) {
              _inner = inner;
              return body;
            },
          ),
        ),
      ),
    );
  }

  String get _month => widget.period ?? DateFormat.yMMMM().format(widget.from);

  int _percent(int part, int whole) => whole == 0 ? 0 : (part * 100 / whole).round();

  Widget _header({required String title, Color? dot, required String meta, required int total, String? share, bool back = false, required bool desktop}) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(back ? 8 : 20, desktop ? 12 : 0, desktop ? 8 : 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (back) BackButton(onPressed: _backToList),
              if (dot != null) ...[
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(title, style: theme.textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              if (desktop) CloseButton(onPressed: () => Navigator.of(context).pop()),
            ],
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(start: back ? 12 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meta, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 8,
                  children: [
                    Text(formatMoney(total), style: theme.textTheme.headlineSmall),
                    if (share != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(share, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Drawn only: the amount and percentage beside it already say this, and
  // a screen reader would read the bar as a stray number.
  Widget _bar(double share, Color color) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(
        value: share.clamp(0.0, 1.0),
        minHeight: 3,
        color: color,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
    ),
  );

  // Every slice, ranked: how a slice too small to tap, or past the legend's
  // rows, is reached (and how a screen reader reaches any).
  Widget _list(bool desktop) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final total = _slices.fold<int>(0, (a, s) => a + s.fils);
    final largest = _slices.isEmpty ? 1 : _slices.first.fils;
    final title = switch (widget.kind) {
      PieKind.category => l.chartByCategory,
      PieKind.merchant => l.chartByMerchant,
      PieKind.totals => l.chartMonthTotals,
      PieKind.budget => l.navBudgets, // a budget opens on its entries, never the list
    };
    return CustomScrollView(
      controller: widget.controller,
      slivers: [
        SliverToBoxAdapter(
          child: _header(title: title, meta: '$_month · ${l.drillCategoryCount(_slices.length)}', total: total, desktop: desktop),
        ),
        const SliverToBoxAdapter(child: Divider(height: 1)),
        SliverList.builder(
          itemCount: _slices.length,
          itemBuilder: (_, i) {
            final s = _slices[i];
            return ListTile(
              onTap: () => _open(s),
              leading: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: s.color, shape: BoxShape.circle),
              ),
              minLeadingWidth: 14,
              title: Text(s.label, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Padding(padding: const EdgeInsets.only(top: 6), child: _bar(s.fils / largest, s.color)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(formatMoney(s.fils), style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('${_percent(s.fils, total)}%', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                    ],
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, color: theme.colorScheme.outline),
                ],
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }

  // LCD has one ink: category colours vanish on its green screen.
  Color _catColor(Transaction t) => (AppSettings.appStyle.value == WidgetStyle.lcd ? null : parseHex(t.categoryColor)) ?? Theme.of(context).colorScheme.primary;

  Widget _entries(PieSlice slice, bool desktop) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final inSlice = [
      for (final t in _txs)
        if (_inSlice(t, slice)) t,
    ];
    final chips = _chips(slice, inSlice);
    if (!identical(_chip, _all) && !chips.any((c) => c.key == _chip)) _chip = _all;
    final shown = [
      for (final t in inSlice)
        if (_chipShows(t.categoryId)) t,
    ]..sort((a, b) => b.amountFils != a.amountFils ? b.amountFils.compareTo(a.amountFils) : b.date.compareTo(a.date));
    final total = shown.fold<int>(0, (a, t) => a + t.amountFils);
    final whole = inSlice.fold<int>(0, (a, t) => a + t.amountFils);

    // Its share of the month's spending (or income); none for all of it.
    final income = slice.key == 'income';
    final base = _txs.where((t) => t.type == (income ? 'income' : 'expense')).fold<int>(0, (a, t) => a + t.amountFils);
    final month = DateFormat.MMMM().format(widget.from);
    final share = switch (widget.kind) {
      // Against its limit, for all of it.
      PieKind.budget => identical(_chip, _all) && slice.limitText != null ? l.budgetOfLimit(slice.limitText!) : null,
      PieKind.totals when identical(_chip, _all) => null,
      _ => (income ? l.drillShareOfIncome : l.drillShareOfSpending)(_percent(total, base), month),
    };

    return CustomScrollView(
      controller: widget.controller,
      slivers: [
        SliverToBoxAdapter(
          child: _header(
            title: slice.label,
            dot: slice.color,
            meta: '$_month · ${l.drillEntryCount(shown.length)}',
            total: total,
            share: share,
            back: _fromList,
            desktop: desktop,
          ),
        ),
        if (chips.isNotEmpty)
          SliverToBoxAdapter(
            // A few at most, so built all at once.
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  for (final c in [(key: _all, label: l.drillAll, fils: whole), ...chips])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text('${c.label}  ${formatMoney(c.fils)}'),
                        selected: c.key == _chip,
                        onSelected: (_) => setState(() => _chip = c.key),
                      ),
                    ),
                ],
              ),
            ),
          ),
        const SliverToBoxAdapter(child: Divider(height: 1)),
        SliverList.builder(
          itemCount: shown.length,
          itemBuilder: (_, i) {
            final t = shown[i];
            final color = _catColor(t);
            final merchant = t.merchant?.trim() ?? '';
            final details = [formatDate(t.date), t.categoryName ?? l.uncategorized, if (merchant.isNotEmpty) merchant].join(' · ');
            return Dismissible(
              key: ValueKey(t.id),
              direction: DismissDirection.endToStart,
              background: const SwipeDeleteBackground(),
              // Asked before the row leaves, as in Activity: Cancel keeps it.
              confirmDismiss: (_) => confirmDeleteTransaction(_inner ?? context, t),
              onDismissed: (_) {
                setState(() => _txs.remove(t));
                _delete(t);
              },
              child: ListTile(
                onTap: () => _edit(t),
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Text(t.categoryName?.isNotEmpty == true ? t.categoryName![0].toUpperCase() : '•', style: TextStyle(color: color)),
                ),
                title: Text(t.description.isNotEmpty ? t.description : (t.merchant ?? l.transactionFallback), maxLines: 1, overflow: TextOverflow.ellipsis),
                // The bar is its share of the total above.
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(details, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 5),
                    _bar(total == 0 ? 0 : t.amountFils / total, color),
                  ],
                ),
                trailing: Text(
                  formatMoney(t.amountFils, showSign: t.type == 'income'),
                  style: TextStyle(fontWeight: FontWeight.w600, color: t.type == 'income' ? theme.income : null),
                ),
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}
