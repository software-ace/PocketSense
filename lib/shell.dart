import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/auto_backup.dart';
import 'data/repo.dart';
import 'sync/sync_service.dart';
import 'screens/accounts_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/budgets_screen.dart';
import 'screens/circles_screen.dart';
import 'screens/loans_screen.dart';
import 'screens/recurring_screen.dart';
import 'l10n/l10n.dart';
import 'security/lock_gate.dart';
import 'settings/app_settings.dart';
import 'utils/home_widgets.dart';
import 'utils/recurring_autopost.dart';
import 'utils/reminder_notifications.dart';
import 'utils/platform.dart';
import 'widgets/whats_new.dart';

/// Root scaffold that adapts navigation to the viewport:
/// - Wide (≥ 900 px): left [NavigationRail] with labelled icons, plus Loans,
///   Savings circles and Accounts, which a phone reaches from Home's cards.
/// - Narrow (< 900 px): bottom bar with 4 primary tabs.
/// Categories moved to Settings (gear icon in each tab's app bar).
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<({String peer, int changes})> _arrivals;

  // Daily backup when the app opens or comes back (it may stay alive for
  // days), and sync with paired devices then too.
  @override
  void initState() {
    super.initState();
    AutoBackup.runIfDue();
    SyncService.instance.start().ignore();
    ReminderNotifications.start().ignore();
    // #39: recurring items set to add themselves, in the UI's language.
    RecurringAutoPost.start((description) => context.l10n.recurringSuffix(description)).ignore();
    ReminderNotifications.pending.addListener(_onReminderTap);
    LockGate.unlocked.addListener(_onReminderTap);
    HomeWidgets.start().ignore();
    HomeWidgets.choosing.addListener(_onWidgetTap);
    LockGate.unlocked.addListener(_onWidgetTap);
    // After the first frame, when there's a context to show a dialog from.
    // With a PIN set it opens under the lock screen, seen once unlocked.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showWhatsNewIfUpdated(context);
      _onReminderTap();
      _onWidgetTap();
    });
    _lifecycle = AppLifecycleListener(onResume: () {
      AutoBackup.runIfDue();
      SyncService.instance.resumed().ignore();
      // Time has passed: the 90-day window moves, and Linux shows what's due.
      ReminderNotifications.refresh().ignore();
      // What fell due while it was away goes in now.
      RecurringAutoPost.run().ignore();
      // Spending's day may have changed while the app was away.
      HomeWidgets.refresh().ignore();
    });
    _arrivals = SyncService.instance.arrivals.stream.listen((a) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.syncArrived(a.changes, a.peer))));
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _arrivals.cancel();
    SyncService.instance.stop();
    ReminderNotifications.stop();
    RecurringAutoPost.stop();
    ReminderNotifications.pending.removeListener(_onReminderTap);
    LockGate.unlocked.removeListener(_onReminderTap);
    HomeWidgets.stop();
    HomeWidgets.choosing.removeListener(_onWidgetTap);
    LockGate.unlocked.removeListener(_onWidgetTap);
    super.dispose();
  }

  /// A tapped reminder, once unlocked: Recurring, or the loan or circle it's
  /// about. Create Transaction also posts the recurring item (as its ▶
  /// button does), or opens Record repayment or Record payment.
  void _onReminderTap() {
    final pending = ReminderNotifications.pending.value;
    if (pending == null || !LockGate.unlocked.value || !mounted) return;
    ReminderNotifications.pending.value = null;
    final create = pending.startsWith('create:');
    final [kind, ...rest] = (create ? pending.substring('create:'.length) : pending).split(':');
    final id = int.tryParse(rest.firstOrNull ?? '');
    if (kind == 'recurring') {
      setState(() => _index = _pages.indexWhere((p) => p is RecurringScreen));
      if (create && id != null) _post(id);
    } else if (kind == 'loan' && id != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => LoanScreen(loanId: id, repay: create)));
    } else if (kind == 'circle' && id != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => CircleScreen(circleId: id, pay: create)));
    }
  }

  /// An Account widget without an account, tapped: once unlocked, asks which
  /// of the open accounts it shows.
  Future<void> _onWidgetTap() async {
    final id = HomeWidgets.choosing.value;
    if (id == null || !LockGate.unlocked.value || !mounted) return;
    HomeWidgets.choosing.value = null;
    final accounts = [for (final a in await FinanceRepo().accounts()) if (!a.closed) a];
    if (!mounted) return;
    final uid = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(ctx.l10n.widgetChooseTitle),
        children: [
          for (final a in accounts)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, a.uid),
              child: Row(children: [accountAvatar(a.kind, radius: 16), const SizedBox(width: 12), Expanded(child: Text(a.name))]),
            ),
        ],
      ),
    );
    if (uid != null) await HomeWidgets.setAccount(id, uid);
  }

  Future<void> _post(int recurringId) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final repo = FinanceRepo();
      // Gone (deleted, maybe on another device) since the reminder: nothing to post.
      final r = (await repo.recurring()).where((r) => r.id == recurringId).firstOrNull;
      if (r == null) return;
      await repo.postRecurring(r, description: l.recurringSuffix(r.description));
      messenger.showSnackBar(SnackBar(content: Text(l.postedAsTransaction(r.description))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.postFailed('$e')), backgroundColor: Colors.red));
    }
  }

  static const _pages = <Widget>[
    DashboardScreen(),
    TransactionsScreen(),
    BudgetsScreen(),
    RecurringScreen(),
  ];

  // The rail has room for these; the phone's bottom bar doesn't.
  static const _desktopPages = <Widget>[
    ..._pages,
    LoansScreen(tab: true),
    CirclesScreen(tab: true),
    AccountsScreen(tab: true),
  ];

  // Single source of truth for all tabs (bottom bar + navigation rail).
  List<_Dest> _dests(BuildContext context, {bool desktop = false}) {
    final l = context.l10n;
    return [
      _Dest(Icons.space_dashboard_rounded, l.navHome),
      _Dest(Icons.swap_vert_rounded, l.navActivity),
      _Dest(Icons.price_change_rounded, l.navBudgets),
      _Dest(Icons.repeat_rounded, l.navRecurring),
      if (desktop) ...[
        _Dest(Icons.handshake_outlined, l.loans, HomeSection.loans),
        _Dest(Icons.groups_outlined, l.circles, HomeSection.circles),
        _Dest(Icons.account_balance_wallet_outlined, l.accounts),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (PlatformUi.isDesktop(context)) {
      return _buildDesktop(context);
    }
    return _buildMobile(context);
  }

  Widget _buildDesktop(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AppSettings.homeLayout,
      builder: (context, layout, _) => _rail(context, layout.hidden),
    );
  }

  /// [_index] counts every desktop page; a feature switched off in
  /// Settings → Home page leaves its tab out of the rail, and if it was the
  /// open one, Home shows (and stays, when the feature comes back).
  Widget _rail(BuildContext context, Set<HomeSection> hidden) {
    final all = _dests(context, desktop: true);
    final shown = [for (final (i, d) in all.indexed) if (!hidden.contains(d.section)) i];
    // No setState: this build already shows Home.
    if (!shown.contains(_index)) _index = 0;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: shown.indexOf(_index),
            onDestinationSelected: (i) => setState(() => _index = shown[i]),
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    context.l10n.appTitle,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ),
              ),
            ),
            destinations: [for (final i in shown) all[i]]
                .map((d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.icon,
                          color: Theme.of(context).colorScheme.primary),
                      label: Text(d.label),
                    ))
                .toList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(index: _index, children: _desktopPages),
          ),
        ],
      ),
    );
  }

  Widget _buildMobile(BuildContext context) {
    // Narrowed while on a desktop-only tab: Home.
    final index = _index < _pages.length ? _index : 0;
    return Scaffold(
      body: IndexedStack(index: index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.outline,
        items: _dests(context)
            .map((d) => BottomNavigationBarItem(icon: Icon(d.icon), label: d.label))
            .toList(),
      ),
    );
  }
}

class _Dest {
  final IconData icon;
  final String label;
  /// The feature it opens, which Settings → Home page can switch off.
  final HomeSection? section;
  const _Dest(this.icon, this.label, [this.section]);
}
