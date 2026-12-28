import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/repo.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../security/amount_privacy.dart';
import '../security/lock_gate.dart';
import '../utils/format.dart';
import '../utils/math_expr.dart';
import '../utils/platform.dart';
import '../utils/quick_add.dart';
import '../widgets/category_field.dart';
import '../widgets/description_field.dart';
import '../widgets/account_field.dart';
import '../widgets/amount_field.dart';
import '../widgets/state_views.dart';
import '../widgets/swipe_delete_background.dart';
import '../widgets/data_aware.dart';
import '../widgets/merchant_field.dart';
import '../utils/voice_parser.dart';
import '../widgets/voice_entry_sheet.dart';
import '../settings/app_settings.dart';
import '../settings/app_style.dart';
import 'accounts_screen.dart' show accountAvatar;
import 'loans_screen.dart' show DateField;
import 'settings_screen.dart';
import 'sync_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  /// Today, for the Date presets. Tests move it past midnight.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> with DataAware {
  final _repo = FinanceRepo();
  final _searchCtrl = TextEditingController();
  String? _typeFilter; // null=all, 'income', 'expense'
  // Exact filters beside the type, each combinable with search: one
  // category, merchant and account. Kept whole, so the chip can name it.
  Category? _category;
  // Kept by id: entries store the name, which a rename changes.
  Merchant? _merchant;
  Account? _account;
  // #38: the days shown, picked from a list or as a custom range. A
  // preset's dates are worked out again on each load ([_currentRange]).
  ({String key, DateTime from, DateTime to})? _range;
  // Each shown day's spending (income with the Income filter), over every
  // matching entry that day, for its header.
  Map<DateTime, int> _dayTotals = const {};
  // The Account filter shows once there's more than one, as in the form.
  List<Account> _accounts = const [];
  List<Transaction> _items = [];
  Object? _error;
  bool _loading = true;

  // Picks first, so a renamed merchant is filtered by its new name.
  @override
  void onDataChanged() => _refreshPicks().catchError((_) {}).whenComplete(_load);

  @override
  void initState() {
    super.initState();
    _load();
    _refreshPicks();
    // A request from launch is already waiting; later ones arrive while running.
    QuickAddRequests.pending.addListener(_onQuickAdd);
    LockGate.unlocked.addListener(_onQuickAdd);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onQuickAdd());
  }

  @override
  void dispose() {
    QuickAddRequests.pending.removeListener(_onQuickAdd);
    LockGate.unlocked.removeListener(_onQuickAdd);
    super.dispose();
  }

  /// The home-screen widget or an app-icon shortcut: open the form over
  /// whichever tab is showing, once unlocked (voice would listen under the
  /// lock screen otherwise).
  void _onQuickAdd() {
    final request = QuickAddRequests.pending.value;
    if (request == null || !LockGate.unlocked.value || !mounted) return;
    QuickAddRequests.pending.value = null;
    switch (request) {
      case QuickAdd.voice when voiceEntrySupported:
        _addByVoice();
      case QuickAdd.income:
        _addTransaction(type: 'income');
      case QuickAdd.expense || QuickAdd.voice:
        _addTransaction();
    }
  }

  // Bumped by every load: an older search that answers late is dropped.
  int _loads = 0;

  // How many entries to show; "Show older entries" raises it.
  static const _page = 200;
  int _limit = _page;

  // A full page: there may be older ones.
  bool get _more => _items.length >= _limit;

  void _showOlder() {
    _limit += _page;
    _load();
  }

  Widget _olderButton() => Center(
      child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: TextButton.icon(onPressed: _showOlder, icon: const Icon(Icons.expand_more), label: Text(context.l10n.showOlderEntries))));

  /// Loads with the type filter and whatever is typed in search.
  Future<void> _load() async {
    final load = ++_loads;
    // No spinner here: it shows only before the first load, not per keystroke.
    if (_error != null) setState(() => _error = null);
    try {
      final q = _searchCtrl.text.trim();
      final range = _currentRange();
      final items = await _repo.transactions(
          type: _typeFilter,
          from: range?.from,
          to: range?.to,
          q: q,
          categoryId: _category?.id,
          merchant: _merchant?.name,
          accountId: _account?.id,
          limit: _limit);
      // The loaded days only, but all of each: the page may stop partway
      // through its oldest.
      final totals = items.isEmpty
          ? const <DateTime, int>{}
          : await _repo.dailyTotals(
              type: _typeFilter == 'income' ? 'income' : 'expense',
              from: items.last.date,
              to: items.first.date,
              q: q,
              categoryId: _category?.id,
              merchant: _merchant?.name,
              accountId: _account?.id);
      if (!mounted || load != _loads) return;
      setState(() {
        _items = items;
        _dayTotals = totals;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || load != _loads) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// After a change anywhere (a rename, a delete, sync): each picked filter
  /// follows its item's new name, and one that's gone is cleared.
  Future<void> _refreshPicks() async {
    final accounts = await _repo.accounts();
    final categories = _category == null ? null : await _repo.categories();
    final merchants = _merchant == null ? null : await _repo.merchants();
    if (!mounted) return;
    setState(() {
      _accounts = accounts;
      _account = accounts.where((a) => a.id == _account?.id).firstOrNull;
      _category = categories?.where((c) => c.id == _category?.id).firstOrNull;
      _merchant = merchants?.where((m) => m.id == _merchant?.id).firstOrNull;
    });
  }

  bool get _filtered =>
      _typeFilter != null || _searchCtrl.text.trim().isNotEmpty || _category != null || _merchant != null || _account != null || _range != null;

  void _setType(String? type) {
    setState(() {
      _typeFilter = type;
      // An expense category under Income would only ever show nothing.
      if (type != null && _category?.type != type) _category = null;
    });
    _load();
  }

  void _setFilter(VoidCallback change) {
    setState(change);
    _load();
  }

  /// Category, Merchant and (with more than one) Account: each opens a list
  /// to pick one from; a picked one shows its name and an ✕ to clear it.
  Widget _filters() {
    final l = context.l10n;
    Widget chip(String label, String? picked, IconData icon, Future<void> Function() pick, VoidCallback clear) => picked == null
        ? ActionChip(avatar: Icon(icon, size: 18), label: Text(label), onPressed: pick)
        : InputChip(avatar: Icon(icon, size: 18), label: Text(picked), selected: true, onPressed: pick, onDeleted: () => _setFilter(clear));
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Wrap(spacing: 8, runSpacing: 8, children: [
        // Its menu drops from the chip on the desktop, so it needs the chip's place.
        Builder(
          builder: (anchor) => chip(l.date, _range == null ? null : _rangeName(_currentRange()!), Icons.calendar_month_outlined, () => _pickDate(anchor), () => _range = null),
        ),
        chip(l.category, _category?.name, Icons.category_outlined, _pickCategory, () => _category = null),
        chip(l.merchant, _merchant?.name, Icons.storefront_outlined, _pickMerchant, () => _merchant = null),
        if (_accounts.length > 1 || _account != null)
          chip(l.account, _account?.name, Icons.account_balance_wallet_outlined, _pickAccount, () => _account = null),
      ]),
    );
  }

  Future<void> _pickCategory() async {
    // Only the chosen type's categories: the others would match nothing.
    final cats = [for (final c in await _repo.categories()) if (_typeFilter == null || c.type == _typeFilter) c];
    if (!mounted) return;
    // Each parent then its subcategories, indented; a parent takes them in.
    final picked = await _pickFrom<Category>(context.l10n.category, [
      for (final c in Category.tree(cats))
        (
          label: c.name,
          value: c,
          leading: Padding(
            padding: EdgeInsetsDirectional.only(start: c.parentId == null ? 0 : 20),
            child: CircleAvatar(radius: 7, backgroundColor: parseHex(c.color) ?? Colors.grey),
          ),
        ),
    ]);
    if (picked != null) _setFilter(() => _category = picked);
  }

  Future<void> _pickMerchant() async {
    final merchants = await _repo.merchants();
    if (!mounted) return;
    final picked = await _pickFrom<Merchant>(context.l10n.merchant, [
      for (final m in merchants) (label: m.name, value: m, leading: null),
    ]);
    if (picked != null) _setFilter(() => _merchant = picked);
  }

  Future<void> _pickAccount() async {
    final l = context.l10n;
    final picked = await _pickFrom<Account>(l.account, [
      for (final a in _accounts) (label: a.closed ? l.accountClosedName(a.name) : a.name, value: a, leading: accountAvatar(a.kind, radius: 14)),
    ]);
    if (picked != null) _setFilter(() => _account = picked);
  }
  // ── Date (#38) ───────────────────────────────────────────────────────

  /// The ranges offered, from today: the last days up to and including
  /// today, and whole months and the year, so entries dated later this
  /// month still show.
  List<({String key, String label, DateTime from, DateTime to})> _datePresets() {
    final l = context.l10n;
    final now = TransactionsScreen.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      (key: 'today', label: l.dateRangeToday, from: today, to: today),
      // Today is the 7th: calendar days, so a clock change can't shift it.
      (key: 'last7', label: l.dateLast7Days, from: DateTime(now.year, now.month, now.day - 6), to: today),
      (key: 'month', label: l.dateThisMonth, from: DateTime(now.year, now.month), to: DateTime(now.year, now.month + 1, 0)),
      (key: 'lastMonth', label: l.dateLastMonth, from: DateTime(now.year, now.month - 1), to: DateTime(now.year, now.month, 0)),
      (key: 'last30', label: l.dateLast30Days, from: DateTime(now.year, now.month, now.day - 29), to: DateTime(now.year, now.month, now.day)),
      (key: 'year', label: l.dateThisYear, from: DateTime(now.year), to: DateTime(now.year, 12, 31)),
    ];
  }

  // "Oct 10 – Oct 20"; with the year when it isn't this one.
  static String _span(DateTime from, DateTime to) {
    final year = TransactionsScreen.now().year;
    final f = from.year == year && to.year == year ? DateFormat.MMMd() : DateFormat.yMMMd();
    return from == to ? f.format(from) : '${f.format(from)} – ${f.format(to)}';
  }

  static const _customRange = 'custom';

  /// The days picked, from today for a preset: one picked before midnight
  /// (or a month's end) moves on with it, as its name says. A custom range
  /// stays as picked.
  ({String key, DateTime from, DateTime to})? _currentRange() {
    final r = _range;
    if (r == null || r.key == _customRange) return r;
    final p = _datePresets().firstWhere((p) => p.key == r.key);
    return (key: p.key, from: p.from, to: p.to);
  }

  /// What the Date chip says once picked: the month, the custom days, or
  /// the preset's name.
  String _rangeName(({String key, DateTime from, DateTime to}) r) => switch (r.key) {
        'month' || 'lastMonth' => DateFormat.yMMMM().format(r.from),
        _customRange => _span(r.from, r.to),
        _ => _datePresets().firstWhere((p) => p.key == r.key).label,
      };

  /// A list on a phone, a menu under the chip ([anchor]) on the desktop.
  /// Custom range opens the date-range picker, typed dates on the desktop.
  Future<void> _pickDate(BuildContext anchor) async {
    final l = context.l10n;
    final desktop = PlatformUi.isDesktop(context);
    final presets = _datePresets();
    final String? key;
    if (desktop) {
      final box = anchor.findRenderObject()! as RenderBox;
      final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
      final below = box.localToGlobal(Offset(0, box.size.height + 4), ancestor: overlay);
      key = await showMenu<String>(
        context: context,
        position: RelativeRect.fromRect(below & const Size(1, 1), Offset.zero & overlay.size),
        // Its rows have no width of their own (a label and its dates, spread
        // apart): without one, the labels squeeze to a letter a line.
        constraints: const BoxConstraints(minWidth: 360, maxWidth: 440),
        items: [
          for (final p in presets)
            CheckedPopupMenuItem(
              value: p.key,
              checked: _range?.key == p.key,
              child: Row(children: [
                Expanded(child: Text(p.label)),
                const SizedBox(width: 16),
                Text(_span(p.from, p.to), style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
          const PopupMenuDivider(),
          CheckedPopupMenuItem(value: _customRange, checked: _range?.key == _customRange, child: Text(l.dateCustomRange)),
        ],
      );
    } else {
      key = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        // Taller than half the screen when it needs to be, and scrolls past that.
        isScrollControlled: true,
        builder: (c) {
          final theme = Theme.of(c);
          Widget option(String k, String label, String? span) => ListTile(
                leading: Icon(_range?.key == k ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: _range?.key == k ? theme.colorScheme.primary : null),
                title: Text(label),
                trailing: span == null ? null : Text(span, style: theme.textTheme.bodySmall),
                onTap: () => Navigator.pop(c, k),
              );
          return SafeArea(
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 8), child: Text(l.date, style: theme.textTheme.titleMedium)),
                for (final p in presets) option(p.key, p.label, _span(p.from, p.to)),
                option(_customRange, l.dateCustomRange, null),
              ]),
            ),
          );
        },
      );
    }
    if (key == null || !mounted) return;
    if (key != _customRange) {
      final p = presets.firstWhere((p) => p.key == key);
      _setFilter(() => _range = (key: p.key, from: p.from, to: p.to));
      return;
    }
    final now = TransactionsScreen.now();
    final current = _currentRange();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
      initialDateRange: current == null ? null : DateTimeRange(start: current.from, end: current.to),
      initialEntryMode: desktop ? DatePickerEntryMode.input : DatePickerEntryMode.calendar,
    );
    if (picked == null || !mounted) return;
    _setFilter(() => _range = (key: _customRange, from: DateUtils.dateOnly(picked.start), to: DateUtils.dateOnly(picked.end)));
  }


  Future<T?> _pickFrom<T>(String title, List<_Option<T>> options) => showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _FilterPicker<T>(title: title, options: options),
      );

  Future<void> _addTransaction({String type = 'expense'}) => addTransaction(context, type: type);

  Future<void> _addByVoice() => addByVoice(context);

  Future<void> _editTransaction(Transaction t) => editTransaction(context, t);

  Future<bool> _confirmDelete(Transaction t) => confirmDeleteTransaction(context, t);

  /// [confirmed]: a swipe already asked (in confirmDismiss).
  Future<void> _delete(Transaction t, {bool confirmed = false}) async {
    if (!confirmed && !await _confirmDelete(t)) return;
    try {
      await _repo.deleteTransaction(t.id);
    } catch (e) {
      if (!mounted) return;
      _toast(context.l10n.deleteFailed('$e'));
      await _load(); // brings back a row a swipe took away
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final desktop = PlatformUi.isDesktop(context);

    if (desktop) return _buildDesktop(theme);
    return _buildMobile(theme);
  }

  List<ButtonSegment<String>> _typeSegments(AppLocalizations l) => [
        ButtonSegment(value: '', label: Text(l.all)),
        ButtonSegment(value: 'expense', label: Text(l.expense)),
        ButtonSegment(value: 'income', label: Text(l.income)),
      ];

  Widget _buildDesktop(ThemeData theme) {
    final pad = PlatformUi.hPadding(context);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.navActivity),
        actions: [
          if (voiceEntrySupported) IconButton(icon: const Icon(Icons.mic_none), tooltip: l.addByVoice, onPressed: _addByVoice),
          IconButton(icon: const Icon(Icons.add), tooltip: l.addTransaction, onPressed: _addTransaction),
          const AmountsButton(),
          const SyncButton(),
          const SettingsButton(),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(pad, 12, pad, 12),
        child: Column(children: [
          Row(children: [
            Expanded(
              flex: 3,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(hintText: l.searchTransactions, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), isDense: true, prefixIcon: const Icon(Icons.search)),
                onChanged: (_) => _load(),
              ),
            ),
            const SizedBox(width: 12),
            SegmentedButton<String>(
              segments: _typeSegments(l),
              selected: {_typeFilter ?? ''},
              onSelectionChanged: (s) => _setType(s.first.isEmpty ? null : s.first),
            ),
          ]),
          const SizedBox(height: 10),
          _filters(),
          const SizedBox(height: 12),
          Expanded(child: _buildBody(theme, desktop: true)),
        ]),
      ),
    );
  }

  Widget _buildMobile(ThemeData theme) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.navActivity),
        actions: const [AmountsButton(), SyncButton(), SettingsButton()],
      ),
      // Both ways to add sit in thumb reach; the app bar keeps only status.
      floatingActionButton: const AddEntryFab(),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(hintText: l.search, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), isDense: true, prefixIcon: const Icon(Icons.search)),
            onChanged: (_) => _load(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SegmentedButton<String>(
            segments: _typeSegments(l),
            selected: {_typeFilter ?? ''},
            onSelectionChanged: (s) => _setType(s.first.isEmpty ? null : s.first),
          ),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: _filters()),
        Expanded(child: _buildBody(theme, desktop: false)),
      ]),
    );
  }

  Widget _buildBody(ThemeData theme, {required bool desktop}) {
    if (_loading) return const LoadingView();
    if (_error != null) return ErrorView(message: _error.toString(), onRetry: _load);
    if (_items.isEmpty && _filtered) {
      return EmptyView(icon: Icons.search_off, title: context.l10n.noMatchingTransactions, subtitle: context.l10n.noMatchingTransactionsHint);
    }
    if (_items.isEmpty) return EmptyView(icon: Icons.receipt_long, title: context.l10n.noTransactionsYet, subtitle: context.l10n.noTransactionsHint);

    if (desktop) return _table(theme);
    return _mobileList(theme);
  }

  // Entries by day, newest first, as loaded.
  List<(DateTime, List<Transaction>)> _days() {
    final days = <(DateTime, List<Transaction>)>[];
    for (final t in _items) {
      final d = DateUtils.dateOnly(t.date);
      if (days.isEmpty || days.last.$1 != d) days.add((d, []));
      days.last.$2.add(t);
    }
    return days;
  }

  /// A day's header, pinned while its entries scroll under it: the date,
  /// and what was spent that day (received, with the Income filter).
  Widget _dayHeader(DateTime day, {required bool desktop}) {
    final l = context.l10n;
    final total = _dayTotals[day] ?? 0;
    final now = DateTime.now();
    final name = (desktop ? DateFormat.yMMMMEEEEd() : (day.year == now.year ? DateFormat.MMMEd() : DateFormat.yMMMEd())).format(day);
    return SliverPersistentHeader(
      pinned: true,
      delegate: _DayHeader(
        day: name,
        total: total == 0 ? null : (_typeFilter == 'income' ? l.dayReceived : l.daySpent)(formatMoney(total)),
        // Tall enough for the system's text size.
        height: MediaQuery.textScalerOf(context).scale(20) + 16,
        padding: 16,
      ),
    );
  }

  // The desktop's table. Description gets the room a Date column had: the
  // day rows carry the date.
  Widget _table(ThemeData theme) {
    final l = context.l10n;
    Widget row(List<Widget> cells, {double height = 48}) => SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(flex: 22, child: cells[0]),
              const SizedBox(width: 16),
              Expanded(flex: 12, child: cells[1]),
              const SizedBox(width: 16),
              Expanded(flex: 12, child: cells[2]),
              const SizedBox(width: 16),
              SizedBox(width: 80, child: cells[3]),
              const SizedBox(width: 16),
              SizedBox(width: 130, child: Align(alignment: AlignmentDirectional.centerEnd, child: cells[4])),
              SizedBox(width: 88, child: cells[5]),
            ]),
          ),
        );
    final head = theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final line = BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5));
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        row([Text(l.description, style: head), Text(l.category, style: head), Text(l.merchant, style: head), Text(l.type, style: head), Text(l.amount, style: head), const SizedBox()],
            height: 44),
        const Divider(height: 1),
        Expanded(
          child: CustomScrollView(slivers: [
            for (final (day, entries) in _days())
              SliverMainAxisGroup(slivers: [
                _dayHeader(day, desktop: true),
                SliverList.builder(
                  itemCount: entries.length,
                  itemBuilder: (_, i) {
                    final t = entries[i];
                    final income = t.type == 'income';
                    return DecoratedBox(
                      decoration: BoxDecoration(border: Border(bottom: line)),
                      child: row([
                        Text(t.description.isNotEmpty ? t.description : (t.merchant ?? l.transactionFallback),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis, maxLines: 1),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: _catColor(t).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                            child: Text(t.categoryName ?? l.uncategorized,
                                style: TextStyle(fontSize: 12, color: _catColor(t)), overflow: TextOverflow.ellipsis, maxLines: 1),
                          ),
                        ),
                        Text(t.merchant ?? '—', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis, maxLines: 1),
                        Text(income ? l.income : l.expense, style: TextStyle(fontSize: 12, color: income ? theme.income : theme.expense)),
                        Text(formatMoney(t.amountFils, showSign: income),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: income ? theme.income : null)),
                        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          IconButton(icon: const Icon(Icons.edit_outlined, size: 18), tooltip: l.edit, onPressed: () => _editTransaction(t), visualDensity: VisualDensity.compact),
                          IconButton(icon: const Icon(Icons.delete_outline, size: 18), tooltip: l.delete, onPressed: () => _delete(t), visualDensity: VisualDensity.compact),
                        ]),
                      ]),
                    );
                  },
                ),
              ]),
            if (_more) SliverToBoxAdapter(child: _olderButton()),
          ]),
        ),
      ]),
    );
  }

  Widget _mobileList(ThemeData theme) {
    final l = context.l10n;
    return CustomScrollView(slivers: [
      for (final (day, entries) in _days())
        SliverMainAxisGroup(slivers: [
          _dayHeader(day, desktop: false),
          SliverList.builder(
            itemCount: entries.length,
            itemBuilder: (_, i) {
              final t = entries[i];
              final merchant = t.merchant?.trim() ?? '';
              return Dismissible(
                key: ValueKey(t.id),
                direction: DismissDirection.endToStart,
                background: const SwipeDeleteBackground(),
                // Asked before the row leaves: Cancel keeps it in place.
                confirmDismiss: (_) => _confirmDelete(t),
                onDismissed: (_) {
                  setState(() => _items.remove(t));
                  _delete(t, confirmed: true);
                },
                child: ListTile(
                  onTap: () => _editTransaction(t),
                  onLongPress: () => _mobileActionSheet(t),
                  leading: CircleAvatar(
                      radius: 18,
                      backgroundColor: _catColor(t).withValues(alpha: 0.15),
                      child: Text(t.categoryName?.isNotEmpty == true ? t.categoryName![0].toUpperCase() : '•', style: TextStyle(color: _catColor(t)))),
                  title: Text(t.description.isNotEmpty ? t.description : (t.merchant ?? l.transactionFallback)),
                  // The day's header has the date.
                  subtitle: Text([t.categoryName ?? l.uncategorized, if (merchant.isNotEmpty) merchant].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Text(formatMoney(t.amountFils, showSign: t.type == 'income'),
                      style: TextStyle(fontWeight: FontWeight.w600, color: t.type == 'income' ? theme.income : null)),
                ),
              );
            },
          ),
        ]),
      if (_more) SliverToBoxAdapter(child: _olderButton()),
      // Room below the last row so the floating add button never covers it.
      const SliverToBoxAdapter(child: SizedBox(height: 88)),
    ]);
  }

  void _mobileActionSheet(Transaction t) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.edit_outlined), title: Text(ctx.l10n.edit), onTap: () { Navigator.pop(ctx); _editTransaction(t); }),
          ListTile(leading: Icon(Icons.delete_outline, color: Theme.of(ctx).colorScheme.error), title: Text(ctx.l10n.delete, style: TextStyle(color: Theme.of(ctx).colorScheme.error)), onTap: () { Navigator.pop(ctx); _delete(t); }),
        ]),
      ),
    );
  }

  // LCD has one ink: category colours vanish on its green screen.
  Color _catColor(Transaction t) =>
      (AppSettings.appStyle.value == WidgetStyle.lcd ? null : parseHex(t.categoryColor)) ?? Theme.of(context).colorScheme.primary;

}

/// Opens [t] in the entry form and saves the changes. Returns the category
/// it was saved in, or null when the form was closed without saving or the
/// save failed (said in a snackbar).
Future<({int? categoryId})?> editTransaction(BuildContext context, Transaction t) async {
  final draft = await showModalBottomSheet<_TxDraft>(
    context: context,
    isScrollControlled: true,
    builder: (c) => _TxFormSheet(existing: t),
  );
  if (draft == null || !context.mounted) return null;
  final l = context.l10n;
  try {
    await FinanceRepo().updateTransaction(
      t.id,
      amountFils: draft.amountFils,
      type: draft.type,
      date: draft.date,
      description: draft.description,
      merchant: draft.merchant,
      categoryId: draft.categoryId,
      accountId: draft.accountId,
    );
    return (categoryId: draft.categoryId);
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.updateFailed('$e'))));
    return null;
  }
}

/// Asks before an entry is deleted, naming it and its amount.
Future<bool> confirmDeleteTransaction(BuildContext context, Transaction t) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(c.l10n.deleteTransactionTitle),
      content: Text('${t.description.isNotEmpty ? t.description : (t.merchant ?? c.l10n.transactionFallback)} (${formatMoney(t.amountFils)})'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(c.l10n.delete)),
      ],
    ),
  );
  return ok == true;
}

/// Opens the new-entry form and saves what it returns; open tabs reload by
/// themselves. [accountId]: the account it starts in (an account's own
/// screen); null is the default.
Future<void> addTransaction(BuildContext context, {String type = 'expense', int? accountId}) async {
  final draft = await showModalBottomSheet<_TxDraft>(
    context: context,
    isScrollControlled: true,
    builder: (c) => _TxFormSheet(type: type, accountId: accountId),
  );
  if (draft == null || !context.mounted) return;
  final l = context.l10n;
  try {
    await FinanceRepo().insertTransaction(
      amountFils: draft.amountFils,
      type: draft.type,
      date: draft.date,
      description: draft.description,
      merchant: draft.merchant,
      categoryId: draft.categoryId,
      accountId: draft.accountId,
    );
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.addFailed('$e'))));
  }
}

/// Speak → parse → the normal form, pre-filled, so nothing is saved
/// without the user checking it.
Future<void> addByVoice(BuildContext context) async {
  final heard = await showVoiceEntrySheet(context);
  if (heard == null || !context.mounted) return;
  final repo = FinanceRepo();
  final starterNames = starterCategoryNames(context.l10n);
  final guess = parseVoiceEntry(heard, categories: await repo.categories(), starterNames: starterNames);
  if (!context.mounted) return;
  final draft = await showModalBottomSheet<_TxDraft>(
    context: context,
    isScrollControlled: true,
    builder: (c) => _TxFormSheet(voice: guess, heard: heard),
  );
  if (draft == null || !context.mounted) return;
  final l = context.l10n;
  try {
    await repo.insertTransaction(
      amountFils: draft.amountFils,
      type: draft.type,
      date: draft.date,
      description: draft.description,
      merchant: draft.merchant,
      categoryId: draft.categoryId,
      accountId: draft.accountId,
    );
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.addFailed('$e'))));
  }
}

/// The phone's way to add an entry (Home and Activity): where voice entry
/// works, a pill split in two, [ 🎤 | + Add ]; elsewhere just + Add.
class AddEntryFab extends StatelessWidget {
  const AddEntryFab({super.key});

  @override
  Widget build(BuildContext context) {
    // heroTag null: Home's and Activity's live side by side in the tabs.
    if (!voiceEntrySupported) {
      return FloatingActionButton.extended(heroTag: null, onPressed: () => addTransaction(context), icon: const Icon(Icons.add), label: Text(context.l10n.add));
    }
    final scheme = Theme.of(context).colorScheme;
    final fg = scheme.onPrimaryContainer;
    return Material(
      color: scheme.primaryContainer,
      elevation: 6,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 56,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Tooltip(
            message: context.l10n.addByVoice,
            child: InkWell(
              onTap: () => addByVoice(context),
              child: SizedBox(height: 56, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Icon(Icons.mic_none, color: fg))),
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, indent: 14, endIndent: 14, color: fg.withValues(alpha: 0.3)),
          InkWell(
            onTap: () => addTransaction(context),
            child: SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 20, 0),
                child: Row(children: [
                  Icon(Icons.add, color: fg),
                  const SizedBox(width: 8),
                  Text(context.l10n.add, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg)),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _TxDraft {
  final int amountFils;
  final String type;
  final String description;
  final String? merchant;
  final int? categoryId;
  final int? accountId;
  final DateTime date;
  _TxDraft(this.amountFils, this.type, this.description, {required this.date, this.merchant, this.categoryId, this.accountId});
}

class _TxFormSheet extends StatefulWidget {
  final Transaction? existing;
  final VoiceDraft? voice; // pre-fill from a spoken sentence
  final String? heard;
  final String? type; // a new one's starting type
  final int? accountId; // a new one's account; null is the default
  const _TxFormSheet({this.existing, this.voice, this.heard, this.type, this.accountId});
  @override
  State<_TxFormSheet> createState() => _TxFormSheetState();
}

class _TxFormSheetState extends State<_TxFormSheet> {
  late final int? _initialFils = widget.existing?.amountFils ?? widget.voice?.amountFils;
  late final _amtCtrl = TextEditingController(text: _initialFils != null ? amountToInput(_initialFils) : '');
  late final _descCtrl = TextEditingController(text: widget.existing?.description ?? widget.voice?.description ?? '');
  late final _merchCtrl = TextEditingController(text: widget.existing?.merchant ?? widget.voice?.merchant ?? '');
  late String _type = widget.existing?.type ?? widget.voice?.type ?? widget.type ?? 'expense';
  late int? _catId = widget.existing?.categoryId ?? widget.voice?.categoryId;
  late int? _accountId = widget.existing?.accountId ?? widget.accountId;
  late DateTime _date = widget.existing?.date ?? widget.voice?.date ?? todayDate();
  List<dynamic> _cats = [];
  // What the picked description suggestion filled in, so its ✕ can take
  // it back (only while a field still holds it).
  int? _suggestedCat;
  String? _suggestedMerchant;
  final _formKey = GlobalKey<FormState>();
  // Errors show only after a save attempt, then update as the user types.
  var _autovalidate = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    FinanceRepo().categories().then((c) => setState(() => _cats = c)).catchError((_) {});
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _descCtrl.dispose();
    _merchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = _cats.cast<Category>();
    final isEdit = widget.existing != null;
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      // Keeps Save above the navigation bar: Android 15+ draws apps behind it.
      child: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(isEdit ? l.editTransaction : (widget.heard != null ? l.checkAndSave : l.newTransaction), style: Theme.of(context).textTheme.titleLarge),
          if (widget.heard != null) ...[
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.mic_none, size: 16, color: Theme.of(context).colorScheme.outline),
              const SizedBox(width: 6),
              Expanded(child: Text('"${widget.heard}"', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic, color: Theme.of(context).colorScheme.outline))),
            ]),
          ],
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'expense', label: Text(l.expense)),
              ButtonSegment(value: 'income', label: Text(l.income)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() {
              _type = s.first;
              // An expense category can't stay selected on an income, and vice versa.
              if (!cats.any((c) => c.id == _catId && c.type == _type)) _catId = null;
            }),
          ),
          const SizedBox(height: 16),
          AmountField(controller: _amtCtrl, label: l.amount),
          const SizedBox(height: 12),
          DateField(
            label: l.date,
            value: _date,
            onPicked: (d) => setState(() => _date = d),
            // A little ahead, for bills you already know are coming.
            lastDate: () {
              final t = todayDate();
              return DateTime(t.year + 1, t.month, t.day);
            }(),
          ),
          const SizedBox(height: 12),
          DescriptionField(
            controller: _descCtrl,
            type: _type,
            cats: cats,
            // Its last category and merchant, only where none is chosen yet;
            // one an earlier pick filled in isn't a choice, so it's replaced.
            onPicked: (picked) {
              final category = cats.where((c) => c.id == picked.categoryId && c.type == _type).firstOrNull;
              final catFree = _catId == null || _catId == _suggestedCat;
              final merchantFree = _merchCtrl.text.trim().isEmpty || _merchCtrl.text == _suggestedMerchant;
              final fillCategory = catFree && category != null;
              final fillMerchant = merchantFree && picked.merchant != null;
              setState(() {
                // The earlier pick's, where this one has none to give.
                if (catFree && !fillCategory && _suggestedCat != null) _catId = null;
                if (merchantFree && !fillMerchant && _suggestedMerchant != null) _merchCtrl.clear();
                if (fillCategory) _catId = category.id;
                if (fillMerchant) _merchCtrl.text = picked.merchant!;
                _suggestedCat = fillCategory ? category.id : null;
                _suggestedMerchant = fillMerchant ? picked.merchant : null;
              });
              if (fillCategory && fillMerchant) return l.filledCategoryMerchant(picked.text);
              if (fillCategory) return l.filledCategory(picked.text);
              if (fillMerchant) return l.filledMerchant(picked.text);
              return null;
            },
            // Changed since, by hand: kept.
            onCleared: () => setState(() {
              if (_suggestedCat != null && _catId == _suggestedCat) _catId = null;
              if (_suggestedMerchant != null && _merchCtrl.text == _suggestedMerchant) _merchCtrl.clear();
              _suggestedCat = null;
              _suggestedMerchant = null;
            }),
          ),
          const SizedBox(height: 12),
          MerchantField(controller: _merchCtrl),
          const SizedBox(height: 12),
          CategoryField(cats: cats, type: _type, value: _catId, onChanged: (v) => setState(() => _catId = v)),
          AccountField(value: _accountId, onChanged: (v) => setState(() => _accountId = v)),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (!_formKey.currentState!.validate()) {
                setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
                return;
              }
              final fils = filsFromInput(_amtCtrl.text)!;
              final desc = _descCtrl.text.trim();
              final merch = _merchCtrl.text.trim();
              // Saved as typed (maybe empty): the fallback title is filled in when
              // shown, so it follows the UI language instead of the one at save time.
              Navigator.pop(context, _TxDraft(fils, _type, desc, date: _date, merchant: merch.isEmpty ? null : merch, categoryId: _catId, accountId: _accountId));
            },
            child: Text(l.save),
          ),
          ]),
        ),
      )),
    );
  }
}

typedef _Option<T> = ({String label, T value, Widget? leading});

/// A list to pick one filter value from, with a search box once it's long.
class _FilterPicker<T> extends StatefulWidget {
  const _FilterPicker({super.key, required this.title, required this.options});
  final String title;
  final List<_Option<T>> options;

  @override
  State<_FilterPicker<T>> createState() => _FilterPickerState<T>();
}

class _FilterPickerState<T> extends State<_FilterPicker<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = _query.trim().toLowerCase();
    final shown = [for (final o in widget.options) if (q.isEmpty || o.label.toLowerCase().contains(q)) o];
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (widget.options.length > 8)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(hintText: l.search, isDense: true, prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          if (widget.options.isEmpty || shown.isEmpty)
            Padding(padding: const EdgeInsets.all(24), child: Text(l.noMatchingTransactions, textAlign: TextAlign.center))
          else
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final o in shown) ListTile(leading: o.leading, title: Text(o.label), onTap: () => Navigator.pop(context, o.value)),
              ]),
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

/// A day's header in Activity: its date, and the day's total if any.
class _DayHeader extends SliverPersistentHeaderDelegate {
  _DayHeader({required this.day, required this.total, required this.height, required this.padding});
  final String day;
  final String? total;
  final double height, padding;

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Container(
        height: height,
        color: theme.colorScheme.surfaceContainer,
        padding: EdgeInsets.symmetric(horizontal: padding),
        child: Row(children: [
          Expanded(child: Text(day, style: theme.textTheme.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (total != null) Text(total!, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }

  @override
  bool shouldRebuild(_DayHeader old) => old.day != day || old.total != total || old.height != height || old.padding != padding;
}
