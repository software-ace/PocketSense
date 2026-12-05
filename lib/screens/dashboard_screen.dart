import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../data/repo.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../security/amount_privacy.dart';
import '../settings/app_settings.dart';
import '../utils/format.dart';
import '../utils/platform.dart';
import '../widgets/state_views.dart';
import '../widgets/data_aware.dart';
import '../settings/manage_accounts_screen.dart';
import '../settings/app_style.dart';
import 'accounts_screen.dart';
import 'budgets_screen.dart' show budgetLabel;
import 'chart_drilldown.dart';
import 'circles_screen.dart';
import 'loans_screen.dart';
import 'settings_screen.dart';
import 'sync_screen.dart';
import 'transactions_screen.dart' show AddEntryFab;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

/// The charts on Home that show a month you pick, each its own.
enum _Chart { category, merchant, totals, budgets }

class _DashboardScreenState extends State<DashboardScreen> with DataAware {
  final _repo = FinanceRepo();
  bool _loading = true;
  Object? _error;

  ({int income, int expense})? _month;
  ({int income, int expense})? _year;
  List<Transaction> _recent = [];
  List<({int? id, String? label, int fils, String? color})> _byCategory = [];
  List<({String key, String? label, int fils})> _byMerchant = [];
  List<({DateTime month, int income, int expense})> _monthly = [];
  // The month each picker chart shows; one not in here follows the current month.
  final _picked = <_Chart, DateTime>{};
  ({int income, int expense}) _pickedTotals = (income: 0, expense: 0);
  List<DateTime> _dataMonths = [];
  ({List<int> thisMonth, List<int> lastMonth}) _pace = (thisMonth: const [], lastMonth: const []);
  List<int> _weekday = const [];
  List<({DateTime day, int fils})> _daily = [];
  List<Loan> _loans = [];
  List<Circle> _circles = [];
  List<Account> _accounts = [];
  // #43: Budget vs Spending. A null budget: all of them.
  List<Budget> _budgets = [];
  int? _budgetId;
  List<({DateTime month, int spentFils, int? limitFils})> _budgetMonths = [];
  // The slice a mouse is over, per pie: named in its middle (desktop).
  final _hovered = <_Chart, int>{};

  @override
  void onDataChanged() => _load();

  @override
  void initState() {
    super.initState();
    _load();
    AppSettings.homeLayout.addListener(_onLayout);
  }

  void _onLayout() => setState(() {});

  @override
  void dispose() {
    AppSettings.homeLayout.removeListener(_onLayout);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      // A reload after a change keeps what's shown, and where Home is
      // scrolled to: a spinner in its place would jump it back to the top,
      // behind an open sheet too.
      _loading = _month == null;
      _error = null;
    });
    try {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final yearStart = DateTime(now.year, 1, 1);

      final results = await Future.wait([
        _repo.totals(monthStart, now),
        _repo.totals(yearStart, now),
        _repo.transactions(limit: 8),
        _repo.spendingByCategory(_pickedFrom(_Chart.category, now), _pickedTo(_Chart.category, now)),
        _repo.dailySpending(end: now, days: 30),
        _repo.spendingByMerchant(_pickedFrom(_Chart.merchant, now), _pickedTo(_Chart.merchant, now)),
        _repo.monthlyTotals(now),
        _repo.monthPace(now),
        _repo.weekdayAverages(now),
        _repo.loans(),
        _repo.transactionMonths(),
        _repo.totals(_pickedFrom(_Chart.totals, now), _pickedTo(_Chart.totals, now)),
        _repo.accounts(),
        _repo.circles(),
        _repo.budgets(),
        _repo.budgetMonths(_pickedFrom(_Chart.budgets, now).year, budgetId: _budgetId),
      ]);

      if (!mounted) return;
      setState(() {
        _month = results[0] as ({int income, int expense});
        _year = results[1] as ({int income, int expense});
        _recent = results[2] as List<Transaction>;
        _byCategory = results[3] as List<({int? id, String? label, int fils, String? color})>;
        _daily = results[4] as List<({DateTime day, int fils})>;
        _byMerchant = results[5] as List<({String key, String? label, int fils})>;
        _monthly = results[6] as List<({DateTime month, int income, int expense})>;
        _pace = results[7] as ({List<int> thisMonth, List<int> lastMonth});
        _weekday = results[8] as List<int>;
        _loans = results[9] as List<Loan>;
        _dataMonths = results[10] as List<DateTime>;
        _pickedTotals = results[11] as ({int income, int expense});
        _accounts = results[12] as List<Account>;
        _circles = results[13] as List<Circle>;
        _budgets = results[14] as List<Budget>;
        _budgetMonths = results[15] as List<({DateTime month, int spentFils, int? limitFils})>;
        _loading = false;
      });
      // The budget it showed was deleted: back to all of them.
      if (_budgetId != null && !_budgets.any((b) => b.id == _budgetId)) _pickBudget(null);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  // A chart's picked month: all of a past one; the current one up to today.
  DateTime _pickedFrom(_Chart c, DateTime now) => _picked[c] ?? DateTime(now.year, now.month);
  DateTime _pickedTo(_Chart c, DateTime now) {
    final m = _picked[c];
    return m == null ? now : DateTime(m.year, m.month + 1, 0);
  }

  // Reloads only that chart, so the rest of Home doesn't flash.
  Future<void> _pickMonth(_Chart c, DateTime month) async {
    final now = DateTime.now();
    setState(() => month.year == now.year && month.month == now.month ? _picked.remove(c) : _picked[c] = month);
    final from = _pickedFrom(c, now), to = _pickedTo(c, now);
    switch (c) {
      case _Chart.category:
        final v = await _repo.spendingByCategory(from, to);
        if (mounted) setState(() => _byCategory = v);
      case _Chart.merchant:
        final v = await _repo.spendingByMerchant(from, to);
        if (mounted) setState(() => _byMerchant = v);
      case _Chart.totals:
        final v = await _repo.totals(from, to);
        if (mounted) setState(() => _pickedTotals = v);
      case _Chart.budgets:
        await _reloadBudgetMonths();
    }
  }

  // The picked month's whole year.
  Future<void> _reloadBudgetMonths() async {
    final v = await _repo.budgetMonths(_pickedFrom(_Chart.budgets, DateTime.now()).year, budgetId: _budgetId);
    if (mounted) setState(() => _budgetMonths = v);
  }

  void _pickBudget(int? id) {
    setState(() => _budgetId = id);
    _reloadBudgetMonths();
  }

  // Which month the chart shows: a year column and a month column, each
  // with ▲ (later) and ▼ (earlier), kept between the oldest month with
  // entries and the current month (or a later one with entries). Tapping
  // either opens the list of all of them, newest first.
  Widget _monthPicker(ThemeData theme, _Chart chart) {
    final l = context.l10n;
    final material = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final current = DateTime(now.year, now.month);
    final selected = _picked[chart] ?? current;
    final months = {current, ..._dataMonths}.toList()..sort((a, b) => b.compareTo(a));
    final newest = months.first, oldest = months.last;
    // A year step can land outside the months there are: stop at the edge.
    DateTime clamp(DateTime m) => m.isAfter(newest) ? newest : (m.isBefore(oldest) ? oldest : m);

    Widget arrow(IconData icon, String tooltip, DateTime to, bool enabled) => IconButton(
          icon: Icon(icon),
          tooltip: tooltip,
          iconSize: 20,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 40, height: 24),
          onPressed: enabled ? () => _pickMonth(chart, clamp(to)) : null,
        );
    Widget column(String text, Widget up, Widget down) => Column(mainAxisSize: MainAxisSize.min, children: [
          up,
          PopupMenuButton<DateTime>(
            tooltip: l.pickMonth,
            initialValue: selected,
            onSelected: (m) => _pickMonth(chart, m),
            itemBuilder: (_) => [
              for (final m in months) CheckedPopupMenuItem(value: m, checked: m == selected, child: Text(DateFormat.yMMM().format(m))),
            ],
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Text(text, style: theme.textTheme.labelLarge)),
          ),
          down,
        ]);

    return Row(key: Key('monthPicker-${chart.name}'), mainAxisSize: MainAxisSize.min, children: [
      column(
        DateFormat.y().format(selected),
        arrow(Icons.keyboard_arrow_up, l.nextYear, DateTime(selected.year + 1, selected.month), selected.year < newest.year),
        arrow(Icons.keyboard_arrow_down, l.previousYear, DateTime(selected.year - 1, selected.month), selected.year > oldest.year),
      ),
      column(
        DateFormat.MMM().format(selected),
        arrow(Icons.keyboard_arrow_up, material.nextMonthTooltip, DateTime(selected.year, selected.month + 1), selected.isBefore(newest)),
        arrow(Icons.keyboard_arrow_down, material.previousMonthTooltip, DateTime(selected.year, selected.month - 1), selected.isAfter(oldest)),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final desktop = PlatformUi.isDesktop(context);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(desktop ? l.navOverview : l.navHome), centerTitle: false, actions: const [AmountsButton(), SyncButton(), SettingsButton()]),
      // #32: add from Home too, without going to Activity first.
      floatingActionButton: desktop ? null : const AddEntryFab(),
      body: RefreshIndicator(
        onRefresh: () => _load(),
        child: CustomScrollView(
          slivers: [
            if (_loading)
            const SliverFillRemaining(child: LoadingView())
          else if (_error != null)
            SliverFillRemaining(
              child: ErrorView(message: _error.toString(), onRetry: _load),
            )
          else ...[
            for (final (i, part) in _sections(theme, desktop).indexed) ...[if (i > 0) _gap, ...part],
            // On a phone, room to scroll the last card out from under the add button.
            SliverToBoxAdapter(child: SizedBox(height: desktop ? 24 : 88)),
          ],
          ],
        ),
      ),
    );
  }

  /// The sections in the order Settings → Home page gives, without hidden
  /// ones (nor, on desktop, the rail's tabs), each as its slivers. On desktop, two half-width cards in a row
  /// share it, side by side.
  List<List<Widget>> _sections(ThemeData theme, bool desktop) {
    final l = context.l10n;
    final layout = AppSettings.homeLayout.value;
    const halves = {HomeSection.category, HomeSection.merchant, HomeSection.pace, HomeSection.weekday};
    Widget card(HomeSection s) => switch (s) {
          HomeSection.daily => _chartCard(theme, l.chartDaily, _buildLineChart()),
          HomeSection.category => _pieCard(theme, l.chartByCategory, _Chart.category, categorySlices(_byCategory, l)),
          HomeSection.merchant => _pieCard(theme, l.chartByMerchant, _Chart.merchant, merchantSlices(_byMerchant, l)),
          HomeSection.monthTotals =>
            _chartCard(theme, l.chartMonthTotals, _buildMonthTotalsChart(), action: _monthPicker(theme, _Chart.totals), height: 280),
          HomeSection.monthly => _chartCard(theme, l.chartMonthly, _buildMonthlyChart()),
          HomeSection.budgets =>
            _chartCard(theme, l.chartBudgetVsSpending, _buildBudgetChart(theme), action: _monthPicker(theme, _Chart.budgets), height: 420),
          HomeSection.pace => _chartCard(theme, l.chartPace, _buildPaceChart()),
          HomeSection.weekday => _chartCard(theme, l.chartWeekday, _buildWeekdayChart()),
          HomeSection.totals => _totals(theme, desktop),
          HomeSection.loans => _loansCard(theme),
          HomeSection.circles => _circlesCard(theme),
          HomeSection.accounts => _accountsCard(theme),
          HomeSection.recent => throw ArgumentError(s), // slivers, below
        };
    final shown = [
      for (final s in layout.order)
        if (!layout.hidden.contains(s) && !(desktop && desktopTabSections.contains(s))) s
    ];
    final out = <List<Widget>>[];
    for (var i = 0; i < shown.length; i++) {
      final s = shown[i];
      if (desktop && halves.contains(s) && i + 1 < shown.length && halves.contains(shown[i + 1])) {
        out.add(_pair(true, card(s), card(shown[++i])));
      } else {
        out.add(s == HomeSection.recent ? _recentActivity(theme) : [_padded(card(s))]);
      }
    }
    return out;
  }

  // This month's income, spending and net, and spending so far this year.
  Widget _totals(ThemeData theme, bool desktop) {
    final l = context.l10n;
    return GridView.count(
      crossAxisCount: desktop ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: desktop ? 2.4 : 1.8,
      children: [
        _statCard(theme, l.statIncomeMonth, formatMoney(_month?.income ?? 0), Icons.arrow_upward, theme.income),
        _statCard(theme, l.statSpentMonth, formatMoney(_month?.expense ?? 0), Icons.arrow_downward, theme.expense),
        _statCard(theme, l.statNetMonth, formatMoney((_month?.income ?? 0) - (_month?.expense ?? 0)), Icons.balance, Colors.blue),
        _statCard(theme, l.statYearTotal, formatMoney(_year?.expense ?? 0), Icons.calendar_month, theme.colorScheme.primary),
      ],
    );
  }

  List<Widget> _recentActivity(ThemeData theme) {
    final l = context.l10n;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(PlatformUi.hPadding(context), 4, PlatformUi.hPadding(context), 8),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(l.recentActivity, style: theme.textTheme.titleMedium),
          ),
        ),
      ),
      if (_recent.isEmpty)
        SliverToBoxAdapter(child: EmptyView(icon: Icons.receipt_long, title: l.noTransactionsYet))
      else
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => _activityTile(theme, _recent[i]),
            childCount: _recent.length,
          ),
        ),
    ];
  }

  Widget _padded(Widget child) =>
      SliverToBoxAdapter(child: Padding(padding: EdgeInsets.symmetric(horizontal: PlatformUi.hPadding(context)), child: child));

  static const _gap = SliverToBoxAdapter(child: SizedBox(height: 12));

  // Two cards: side by side on desktop, one under the other on a phone.
  List<Widget> _pair(bool desktop, Widget a, Widget b) => desktop
      ? [_padded(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: a), const SizedBox(width: 16), Expanded(child: b)]))]
      : [_padded(a), _gap, _padded(b)];

  /// A big amount shrinks to fit its card instead of wrapping (or overflowing).
  static Widget _fit(Widget amount) =>
      FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: amount);

  Widget _statCard(ThemeData theme, String label, String value, IconData icon, Color accent) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: accent),
                const SizedBox(width: 6),
                Expanded(child: Text(label, style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
              ],
            ),
            _fit(Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }

  // Every open account and the total; the way into Accounts and Transfer.
  // Amounts follow Hide amounts here, like the rest of Home.
  Widget _accountsCard(ThemeData theme) {
    final l = context.l10n;
    final open = [for (final a in _accounts) if (!a.closed) a];
    final total = _accounts.fold(0, (sum, a) => sum + a.balanceFils);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountsScreen())),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.account_balance_wallet_outlined, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(child: Text(l.accounts, style: theme.textTheme.titleSmall)),
                const Icon(Icons.chevron_right, size: 20),
              ]),
              const SizedBox(height: 8),
              Text(l.totalBalance, style: theme.textTheme.bodySmall),
              _fit(Text(formatMoney(total), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
            ]),
          ),
        ),
        for (final a in open) AccountTile(account: a),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          child: LayoutBuilder(builder: (_, box) {
            final add = OutlinedButton.icon(onPressed: () => showAccountForm(context), icon: const Icon(Icons.add), label: Text(l.newAccount));
            if (open.length < 2) return add;
            final transfer = FilledButton.icon(onPressed: () => showTransferSheet(context), icon: const Icon(Icons.swap_horiz), label: Text(l.transfer));
            // Side by side only if neither label would wrap in half the row
            // (#31: a 360-wide phone). 66 is Material 3's padding, icon and
            // gap around an icon button's label at 1×; less when text is larger.
            final half = (box.maxWidth - 8) / 2;
            final fits = [l.transfer, l.newAccount].every((t) => _textWidth(t, theme.textTheme.labelLarge!) + 66 <= half);
            return fits
                ? Row(children: [Expanded(child: transfer), const SizedBox(width: 8), Expanded(child: add)])
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [transfer, const SizedBox(height: 8), add]);
          }),
        ),
      ]),
    );
  }

  Widget _loansCard(ThemeData theme) {
    final l = context.l10n;
    final totals = loanTotals(_loans);
    return _owedCard(theme, Icons.handshake_outlined, l.loans, const LoansScreen(), (l.owedToYou, totals.owedToYou), (l.youOwe, totals.youOwe));
  }

  Widget _circlesCard(ThemeData theme) {
    final l = context.l10n;
    final totals = circleTotals(_circles);
    return _owedCard(theme, Icons.groups_outlined, l.circles, const CirclesScreen(), (l.circlesOweYou, totals.owedToYou), (l.youOweCircles, totals.youOwe));
  }

  /// A card that opens [page], with what's owed to you (green when there's
  /// some) and what you owe.
  Widget _owedCard(ThemeData theme, IconData icon, String title, Widget page, (String, int) toYou, (String, int) byYou) {
    Widget total((String, int) t, {bool good = false}) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.$1, style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            _fit(Text(formatMoney(t.$2),
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: good && t.$2 > 0 ? theme.income : null))),
          ]),
        );
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              const Icon(Icons.chevron_right, size: 20),
            ]),
            const SizedBox(height: 10),
            Row(children: [total(toYou, good: true), total(byYou)]),
          ]),
        ),
      ),
    );
  }

  // By Category and By Merchant: as tall as their legend rows, six at most.
  Widget _pieCard(ThemeData theme, String title, _Chart chart, List<PieSlice> slices) => _chartCard(
        theme,
        title,
        _buildPieChart(chart, slices),
        action: _monthPicker(theme, chart),
        height: math.max(200, math.min(slices.length, 6) * _legendRowHeight),
      );

  Widget _chartCard(ThemeData theme, String title, Widget chart, {Widget? action, double height = 200}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              ?action,
            ]),
            const SizedBox(height: 12),
            SizedBox(height: height, child: chart),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart() {
    if (_daily.isEmpty) return Center(child: Text(context.l10n.noData));
    final spots = List.generate(_daily.length, (i) => FlSpot(i.toDouble(), _daily[i].fils / 1000));
    final maxFils = _daily.fold<int>(0, (a, b) => b.fils > a ? b.fils : a);
    // ~4 gridlines on a 1/2/5 step, with the top snapped to a step multiple.
    // (A fixed interval of 1 drew one label per dinar — hundreds, overlapping.)
    final step = _niceStep(maxFils > 0 ? maxFils / 1000 / 4 : 2.5);
    final maxY = ((maxFils / 1000) * 1.1 / step).ceil().clamp(1, 1 << 30) * step;
    final lastIdx = (_daily.length - 1).toDouble();

    // Axes stay left-to-right in Arabic too: days and amounts read that way.
    return Directionality(textDirection: TextDirection.ltr, child: LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        // White text on fl_chart's fixed dark tooltip background, like the
        // other charts; the default uses the line's indigo, unreadable here.
        lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (spots) => [
                      for (final s in spots)
                        LineTooltipItem(formatMoney((s.y * 1000).round()),
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
                    ])),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: step,
          getDrawingHorizontalLine: (v) => FlLine(color: const Color(0x1F000000), strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, interval: step, reservedSize: 44,
              getTitlesWidget: (v, meta) => Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(compactAmount(v), style: const TextStyle(fontSize: 11), textAlign: TextAlign.right))),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, interval: 7, reservedSize: 24,
              getTitlesWidget: (v, meta) {
                final idx = v.toInt();
                if (idx < 0 || idx >= _daily.length) return const SizedBox.shrink();
                // fl_chart always adds a label at the axis end; it collides with
                // the last weekly tick one day earlier.
                if (v == lastIdx && idx % 7 != 0) return const SizedBox.shrink();
                return Padding(padding: const EdgeInsets.only(top: 4), child: Text(DateFormat.MMMd().format(_daily[idx].day)));
              }),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            // Without this the spline dips below $0 next to a spike.
            preventCurveOverShooting: true,
            color: _indigo,
            barWidth: 3,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: true, gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [_indigo.withValues(alpha: 0.2), _indigo.withValues(alpha: 0.02)],
            )),
          ),
        ],
      ),
    ));
  }

  // The style's accent: indigo in Plain.
  Color get _indigo => Theme.of(context).colorScheme.primary;

  // Shared by the trend charts: amounts on the left, [label] under each x.
  FlTitlesData _axes(double step, String Function(int x) label, {double interval = 1}) => FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, interval: step, reservedSize: 44,
              getTitlesWidget: (v, meta) => Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(compactAmount(v), style: const TextStyle(fontSize: 11), textAlign: TextAlign.right))),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, interval: interval, reservedSize: 24,
              getTitlesWidget: (v, meta) => Padding(
                  padding: const EdgeInsets.only(top: 4), child: Text(label(v.toInt()), style: const TextStyle(fontSize: 10)))),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      );

  FlGridData _grid(double step) => FlGridData(
        drawVerticalLine: false,
        horizontalInterval: step,
        getDrawingHorizontalLine: (v) => FlLine(color: const Color(0x1F000000), strokeWidth: 1),
      );

  double _maxY(int maxFils, double step) => ((maxFils / 1000) * 1.1 / step).ceil().clamp(1, 1 << 30) * step;

  Widget _legend(List<(String, Color)> items) => Wrap(spacing: 16, children: [
        for (final (label, color) in items)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12)),
          ]),
      ]);

  BarTouchData _barTooltips() => BarTouchData(
      touchTooltipData: BarTouchTooltipData(
          // White on fl_chart's fixed dark tooltip background: the bar colors
          // (green, red, indigo) vanish on it.
          getTooltipItem: (group, gi, rod, ri) => BarTooltipItem(formatMoney((rod.toY * 1000).round()),
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12))));

  // Income and spending side by side, one pair of bars per month.
  Widget _buildMonthlyChart() {
    final l = context.l10n;
    final maxFils = _monthly.fold<int>(0, (a, m) => math.max(a, math.max(m.income, m.expense)));
    if (maxFils == 0) return Center(child: Text(l.noData));
    final step = _niceStep(maxFils / 1000 / 4);
    BarChartRodData rod(int fils, Color color) =>
        BarChartRodData(toY: fils / 1000, color: color, width: 10, borderRadius: const BorderRadius.vertical(top: Radius.circular(3)));

    return Column(children: [
      // Months read left to right in Arabic too, as on the daily chart.
      Expanded(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: BarChart(BarChartData(
            maxY: _maxY(maxFils, step),
            barGroups: [
              for (final (i, m) in _monthly.indexed)
                BarChartGroupData(x: i, barsSpace: 4, barRods: [rod(m.income, Theme.of(context).income), rod(m.expense, Theme.of(context).expense)]),
            ],
            gridData: _grid(step),
            borderData: FlBorderData(show: false),
            titlesData: _axes(step, (i) => DateFormat.MMM().format(_monthly[i].month)),
            barTouchData: _barTooltips(),
          )),
        ),
      ),
      const SizedBox(height: 8),
      _legend([(l.income, Theme.of(context).income), (l.expense, Theme.of(context).expense)]),
    ]);
  }

  // #43: each month of the picked one's year, what was spent in the
  // budget's categories (all budgets': each category once) against the
  // limit it had that month, dashed. A bar picks its month; the line under
  // them says what it was, and opens its entries.
  Widget _buildBudgetChart(ThemeData theme) {
    final l = context.l10n;
    if (_budgets.isEmpty) return Center(child: Text(l.noBudgets, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)));
    final now = DateTime.now();
    final current = DateTime(now.year, now.month);
    final picked = _pickedFrom(_Chart.budgets, now);
    final top = _budgetMonths.fold<int>(0, (a, m) => m.month.isAfter(current) ? a : math.max(a, math.max(m.spentFils, m.limitFils ?? 0)));
    final budget = _budgets.where((b) => b.id == _budgetId).firstOrNull;
    final sel = _budgetMonths.where((m) => m.month == picked).firstOrNull;
    String monthLabel(DateTime m) {
      final name = DateFormat.yMMMM().format(m);
      return m == current ? l.budgetMonthSoFar(name) : name;
    }

    String spentLine(({DateTime month, int spentFils, int? limitFils}) m) =>
        m.limitFils == null ? l.budgetSpent(formatMoney(m.spentFils)) : l.budgetSpentOf(formatMoney(m.spentFils), formatMoney(m.limitFils));

    Widget bar(int i) {
      final m = _budgetMonths[i];
      final future = m.month.isAfter(current);
      final over = m.limitFils != null && m.spentFils > m.limitFils!;
      return Semantics(
        button: !future,
        selected: m.month == picked,
        label: future
            ? DateFormat.yMMMM().format(m.month)
            : [monthLabel(m.month), spentLine(m), ?_weeklyText(l, budget, m)].join('\n'),
        excludeSemantics: true,
        child: InkWell(
          onTap: future ? null : () => _pickMonth(_Chart.budgets, m.month),
          borderRadius: BorderRadius.circular(6),
          child: Ink(
            decoration: BoxDecoration(
              color: m.month == picked ? theme.colorScheme.primaryContainer.withValues(alpha: 0.6) : null,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(children: [
              Expanded(
                child: LayoutBuilder(builder: (context, c) {
                  double y(int fils) => top == 0 ? 0 : fils / top * c.maxHeight * 0.92;
                  // The whole column, so the limit line spans it, not just the bar.
                  return Stack(fit: StackFit.expand, children: [
                    if (!future)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: 10,
                          height: y(m.spentFils),
                          decoration: BoxDecoration(
                            color: over ? theme.colorScheme.error : _indigo,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ),
                      ),
                    if (!future && m.limitFils != null)
                      Positioned(
                        left: 2,
                        right: 2,
                        bottom: y(m.limitFils!),
                        child: CustomPaint(size: const Size.fromHeight(2), painter: _DashPainter(theme.colorScheme.onSurface)),
                      ),
                  ]);
                }),
              ),
              const SizedBox(height: 4),
              // Numbers: Jan, Jun and Jul would all be J.
              Text('${i + 1}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 2),
            ]),
          ),
        ),
      );
    }

    final note = sel == null ? null : _budgetNote(l, budget, picked);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DropdownButton<int?>(
        value: _budgetId,
        isDense: true,
        // A long budget name ends in … rather than pushing past the card.
        isExpanded: true,
        underline: const SizedBox.shrink(),
        items: [
          DropdownMenuItem(value: null, child: Text(l.budgetsAll)),
          for (final b in _budgets) DropdownMenuItem(value: b.id, child: Text(budgetLabel(l, b), overflow: TextOverflow.ellipsis)),
        ],
        onChanged: _pickBudget,
      ),
      const SizedBox(height: 8),
      // Months read left to right in Arabic too, as on the other charts.
      Expanded(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (var i = 0; i < _budgetMonths.length; i++) Expanded(child: bar(i))]),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(spacing: 16, runSpacing: 4, children: [
        _legend([(l.budgetChartSpent, _indigo), (l.budgetChartOver, theme.colorScheme.error)]),
        Row(mainAxisSize: MainAxisSize.min, children: [
          CustomPaint(size: const Size(16, 2), painter: _DashPainter(theme.colorScheme.onSurface)),
          const SizedBox(width: 6),
          Text(l.budgetChartLimit, style: const TextStyle(fontSize: 12)),
        ]),
      ]),
      // One fact per line, so none breaks mid-sentence, and the way in to
      // the entries a full-width row below, as on the budget cards.
      if (sel != null) ...[
        const Divider(height: 16),
        Text(monthLabel(sel.month), style: theme.textTheme.titleSmall),
        Text(spentLine(sel), style: theme.textTheme.bodyMedium),
        if (_weeklyText(l, budget, sel) case final weekly?)
          Text(weekly, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        Text(
          sel.limitFils == null
              ? l.budgetNoLimit
              : sel.spentFils > sel.limitFils!
                  ? l.overBudgetBy(formatMoney(sel.spentFils - sel.limitFils!))
                  : l.amountRemaining(formatMoney(sel.limitFils! - sel.spentFils)),
          style: theme.textTheme.bodySmall?.copyWith(
              color: sel.limitFils != null && sel.spentFils > sel.limitFils! ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant),
        ),
        if (note != null) Text(note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const Divider(height: 12),
        InkWell(
          onTap: () => _openBudgetEntries(budget, sel),
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(children: [
              Expanded(child: Text(l.seeEntries, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary))),
              Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.primary),
            ]),
          ),
        ),
      ],
    ]);
  }

  // For one weekly budget, how its month's limit was made: "JOD 3.000 a
  // week × 31 days". Alone, the monthly figure reads as a limit nobody set.
  String? _weeklyText(AppLocalizations l, Budget? b, ({DateTime month, int spentFils, int? limitFils}) m) {
    final set = b?.limitSetFor(m.month);
    if (set == null || set.limitFils == null || set.period != 'weekly') return null;
    return l.budgetWeeklyPerDay(formatMoney(set.limitFils!), DateTime(m.month.year, m.month.month + 1, 0).day);
  }

  // A month's limit with, for one weekly budget, how it was made.
  String _limitText(AppLocalizations l, Budget? b, ({DateTime month, int spentFils, int? limitFils}) m) {
    final weekly = _weeklyText(l, b, m);
    return weekly == null ? formatMoney(m.limitFils) : '${formatMoney(m.limitFils)} ($weekly)';
  }

  // What a month needs explained: for all budgets, that weekly ones count
  // per day; for one, that it didn't exist yet or had another limit then.
  // The limit is compared as it was set, never per month, which moves
  // with the month's length.
  String? _budgetNote(AppLocalizations l, Budget? b, DateTime month) {
    if (b == null) {
      final weekly = _budgets.any((x) {
        final set = x.limitSetFor(month);
        return set.limitFils != null && set.period == 'weekly';
      });
      return weekly ? l.budgetWeeklyAll : null;
    }
    final set = b.limitSetFor(month);
    String per(int fils, String period) => (period == 'weekly' ? l.budgetPerWeek : l.budgetPerMonth)(formatMoney(fils));
    if (set.limitFils == null) {
      final start = b.limitHistory.lastWhere((c) => c.limitFils == null).to;
      return l.budgetStarted(budgetLabel(l, b), DateFormat.yMMMM().format(start));
    }
    if (set.limitFils != b.limitFils || set.period != b.period) return l.budgetLimitThen(per(set.limitFils!, set.period), per(b.limitFils, b.period));
    return null;
  }

  void _openBudgetEntries(Budget? b, ({DateTime month, int spentFils, int? limitFils}) m) {
    final l = context.l10n;
    final now = DateTime.now();
    showPieDrilldown(
      context,
      kind: PieKind.budget,
      from: _pickedFrom(_Chart.budgets, now),
      to: _pickedTo(_Chart.budgets, now),
      slice: PieSlice(
        key: b?.id ?? 'all',
        label: b == null ? l.budgetsAll : budgetLabel(l, b),
        fils: 0,
        color: parseHex(b?.categoryColor) ?? _indigo,
        categoryIds: {for (final x in b == null ? _budgets : [b]) ...x.categoryIds},
        limitText: m.limitFils == null ? null : _limitText(l, b, m),
      ),
      desktop: PlatformUi.isDesktop(context),
    );
  }

  // The picked month's income and spending as a pie with their amounts on
  // it. Either one opens its entries.
  Widget _buildMonthTotalsChart() {
    final l = context.l10n;
    final slices = totalsSlices(_pickedTotals, l, Theme.of(context));
    final total = slices.fold<int>(0, (a, s) => a + s.fils);
    if (total == 0) return Center(child: Text(l.noData));
    final hovered = _hovered[_Chart.totals];
    final shown = [for (final s in slices) if (s.fils > 0) s];
    PieChartSectionData section(int i, PieSlice s) => PieChartSectionData(
          value: s.fils.toDouble(),
          color: s.color,
          radius: i == hovered ? 59 : 54,
          // Too thin a slice has no room: the legend has its amount too.
          showTitle: s.fils / total > 0.12,
          // Code and number on two lines, so the amount fits in the ring.
          // + marks income, so the slices don't rely on colour alone.
          title: formatMoney(s.fils, showSign: s.key == 'income').replaceFirst('\u00A0', '\n'),
          titleStyle: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600, color: s.color.computeLuminance() > 0.2 ? Colors.black87 : Colors.white),
        );
    return Column(children: [
      Expanded(child: _tappablePie(_Chart.totals, shown, [for (final (i, s) in shown.indexed) section(i, s)])),
      const SizedBox(height: 4),
      for (final s in slices)
        _legendRow(s.color, Text('${s.label}: ${formatMoney(s.fils)}', style: const TextStyle(fontSize: 12)),
            onTap: s.fils > 0 ? () => _openPie(_Chart.totals, s) : null),
    ]);
  }

  // Spent so far by each day of the month: this month against last month.
  Widget _buildPaceChart() {
    final l = context.l10n;
    final maxFils = math.max(_pace.thisMonth.lastOrNull ?? 0, _pace.lastMonth.lastOrNull ?? 0);
    if (maxFils == 0) return Center(child: Text(l.noData));
    final step = _niceStep(maxFils / 1000 / 4);
    final lastX = math.max(_pace.thisMonth.length, _pace.lastMonth.length) - 1;
    const lastMonthColor = Color(0xFF9CA3AF);
    LineChartBarData line(List<int> fils, Color color, {List<int>? dash}) => LineChartBarData(
          spots: [for (final (i, f) in fils.indexed) FlSpot(i.toDouble(), f / 1000)],
          color: color,
          barWidth: 3,
          dashArray: dash,
          dotData: FlDotData(show: false),
        );

    return Column(children: [
      Expanded(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: LineChart(LineChartData(
            minX: 0,
            maxX: lastX.toDouble(),
            minY: 0,
            maxY: _maxY(maxFils, step),
            lineBarsData: [line(_pace.lastMonth, lastMonthColor, dash: [6, 4]), line(_pace.thisMonth, _indigo)],
            gridData: _grid(step),
            borderData: FlBorderData(show: false),
            // Days 1, 8, 15…; fl_chart also labels the axis end, which would
            // crowd the last of those.
            titlesData: _axes(step, (i) => i % 7 == 0 && lastX - i >= 3 ? '${i + 1}' : '', interval: 7),
            lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (spots) => [
                          for (final s in spots)
                            LineTooltipItem(formatMoney((s.y * 1000).round()),
                                const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
                        ])),
          )),
        ),
      ),
      const SizedBox(height: 8),
      _legend([(l.thisMonth, _indigo), (l.lastMonth, lastMonthColor)]),
    ]);
  }

  // Average spent on each weekday, in the locale's week order (Saturday
  // first in Arabic).
  Widget _buildWeekdayChart() {
    final maxFils = _weekday.fold<int>(0, math.max);
    if (maxFils == 0) return Center(child: Text(context.l10n.noData));
    final step = _niceStep(maxFils / 1000 / 4);
    // firstDayOfWeekIndex counts from Sunday; _weekday starts on Monday.
    final first = (MaterialLocalizations.of(context).firstDayOfWeekIndex + 6) % 7;
    final order = [for (var k = 0; k < 7; k++) (first + k) % 7];

    // 2026-10-19 was a Monday.
    final days = [for (final d in order) DateTime(2026, 10, 19 + d)];

    return LayoutBuilder(builder: (context, box) {
      // Full names ("الأربعاء") can be wider than a bar's slot on a phone;
      // then the one-letter forms.
      String Function(DateTime) name = DateFormat.E().format;
      final slot = (box.maxWidth - 44) / 7 - 4;
      if (days.any((d) => _textWidth(name(d), Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 10)) > slot)) name = DateFormat('EEEEE').format;

      return Directionality(
        textDirection: TextDirection.ltr,
        child: BarChart(BarChartData(
          maxY: _maxY(maxFils, step),
          barGroups: [
            for (final (k, d) in order.indexed)
              BarChartGroupData(x: k, barRods: [
                BarChartRodData(toY: _weekday[d] / 1000, color: _indigo, width: 16, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))),
              ]),
          ],
          gridData: _grid(step),
          borderData: FlBorderData(show: false),
          titlesData: _axes(step, (k) => name(days[k])),
          barTouchData: _barTooltips(),
        )),
      );
    });
  }

  double _textWidth(String text, TextStyle style) {
    // As Text does: the system's Bold text setting widens every label.
    if (MediaQuery.boldTextOf(context)) style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  static double _niceStep(double raw) {
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final norm = raw / mag;
    final nice = norm <= 1 ? 1 : norm <= 2 ? 2 : norm <= 5 ? 5 : 10;
    return nice * mag;
  }

  static const _legendRowHeight = 48.0;

  // The entries behind [slice], or with none, every slice to pick from.
  void _openPie(_Chart chart, PieSlice? slice) {
    final now = DateTime.now();
    showPieDrilldown(
      context,
      kind: switch (chart) { _Chart.category => PieKind.category, _Chart.merchant => PieKind.merchant, _Chart.totals => PieKind.totals, _Chart.budgets => PieKind.budget },
      from: _pickedFrom(chart, now),
      to: _pickedTo(chart, now),
      slice: slice,
      desktop: PlatformUi.isDesktop(context),
    );
  }

  // A legend row is the way into its slice: a full touch target, with a
  // chevron so it looks like one. Slices can be too thin to tap.
  Widget _legendRow(Color? color, Widget label, {VoidCallback? onTap}) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _legendRowHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 6, end: 2),
            child: Row(children: [
              if (color != null) ...[
                Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
                const SizedBox(width: 6),
              ],
              Expanded(child: label),
              if (onTap != null) Icon(Icons.chevron_right, size: 18, color: Theme.of(context).colorScheme.outline),
            ]),
          ),
        ),
      );

  // [slices]: one per section, in order. A tap opens its entries; a mouse
  // over one names it in the middle.
  Widget _tappablePie(_Chart chart, List<PieSlice> slices, List<PieChartSectionData> sections) {
    final hovered = _hovered[chart];
    final named = hovered != null && hovered < slices.length ? slices[hovered] : null;
    return Stack(alignment: Alignment.center, children: [
      PieChart(PieChartData(
        sections: sections,
        centerSpaceRadius: 30,
        sectionsSpace: 2,
        pieTouchData: PieTouchData(touchCallback: (event, response) {
          final i = response?.touchedSection?.touchedSectionIndex ?? -1;
          final slice = i >= 0 && i < slices.length ? slices[i] : null;
          if (event is FlTapUpEvent && slice != null) {
            _openPie(chart, slice);
          } else if (event is FlPointerHoverEvent || event is FlPointerExitEvent) {
            final next = event is FlPointerExitEvent || slice == null ? null : i;
            if (next != _hovered[chart]) setState(() => next == null ? _hovered.remove(chart) : _hovered[chart] = next);
          }
        }),
      )),
      if (named != null)
        IgnorePointer(
          child: SizedBox(
            width: 52,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('${named.label}\n${formatMoney(named.fils)}',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
    ]);
  }

  Widget _buildPieChart(_Chart chart, List<PieSlice> slices) {
    final l = context.l10n;
    final totalFils = slices.fold<int>(0, (a, b) => a + b.fils);
    if (totalFils == 0) return Center(child: Text(l.noExpensesYet));
    final hovered = _hovered[chart];

    final sections = [
      for (final (i, item) in slices.indexed)
        PieChartSectionData(
          value: item.fils / totalFils,
          color: item.color,
          radius: i == hovered ? 60 : 55,
          showTitle: item.fils / totalFils > 0.08,
          title: '${(item.fils * 100 / totalFils).toInt()}%',
          // White is unreadable on light slices (amber, sky blue, gray); switch
          // to dark text there.
          titleStyle: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: item.color.computeLuminance() > 0.2 ? Colors.black87 : Colors.white),
        ),
    ];

    // Six rows fit beside the pie. With more slices: five, and a row that
    // lists every one, so the thinnest are still reachable.
    final crowded = slices.length > 6;
    return Row(
      children: [
        Expanded(child: _tappablePie(chart, slices, sections)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final c in crowded ? slices.take(5) : slices)
              _legendRow(
                c.color,
                Row(children: [
                  Expanded(child: Text(c.label, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 6),
                  Text(formatMoney(c.fils), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ]),
                onTap: () => _openPie(chart, c),
              ),
            if (crowded)
              _legendRow(
                null,
                // In Arabic, "+6" kept left to right, or the plus lands after the number.
                Text(l.drillMore(Directionality.of(context) == TextDirection.rtl ? '\u2066+${slices.length - 5}\u2069' : '+${slices.length - 5}'),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.primary)),
                onTap: () => _openPie(chart, null),
              ),
          ]),
        ),
      ],
    );
  }

  Color _hex(String? css) => parseHex(css) ?? const Color(0xFF9CA3AF);

  // `date` carries no time of day (formatting it always showed 00:00). Show the
  // entry time only when it was recorded on that same day; a back-dated entry's
  // creation time would be misleading.
  String _when(Transaction t) {
    final day = DateFormat.yMMMEd().format(t.date);
    final c = t.createdAt;
    final sameDay = c != null && c.year == t.date.year && c.month == t.date.month && c.day == t.date.day;
    return sameDay ? '$day · ${DateFormat.Hm().format(c)}' : day;
  }

  Widget _activityTile(ThemeData theme, Transaction t) {
    final color = _hex(t.categoryColor);
    return ListTile(
      leading: CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.15), child: Text(t.categoryName?.isNotEmpty == true ? t.categoryName![0].toUpperCase() : '•', style: TextStyle(color: color, fontSize: 14))),
      title: Text(t.description.isNotEmpty ? t.description : (t.merchant ?? context.l10n.transactionFallback), style: const TextStyle(fontSize: 14)),
      subtitle: Text(_when(t), style: const TextStyle(fontSize: 12)),
      trailing: Text(formatMoney(t.amountFils, showSign: t.type == 'income'), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: t.type == 'income' ? theme.income : null)),
    );
  }
}

/// A dashed horizontal line across its width: a budget's limit (#43).
class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 3, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
