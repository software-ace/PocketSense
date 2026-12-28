import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/repo.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../security/amount_privacy.dart';
import '../utils/format.dart';
import '../utils/math_expr.dart';
import '../utils/platform.dart';
import '../widgets/amount_field.dart';
import '../widgets/state_views.dart';
import '../widgets/swipe_delete_background.dart';
import '../widgets/data_aware.dart';
import 'chart_drilldown.dart';
import 'settings_screen.dart';
import 'sync_screen.dart';

/// What a budget is called: its name, else its categories ("Food,
/// Transport", or "Food, Transport +3" past two).
String budgetLabel(AppLocalizations l, Budget b) {
  if (b.name != null) return b.name!;
  final names = b.categoryNames;
  if (names.isEmpty) return l.category;
  final comma = l.localeName.startsWith('ar') ? '، ' : ', ';
  if (names.length <= 2) return names.join(comma);
  return l.budgetCategoriesMore(names.take(2).join(comma), names.length - 2);
}

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});
  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> with DataAware {
  final _repo = FinanceRepo();
  List<({Budget budget, int spentFils, DateTime start, DateTime end})> _budgets = [];
  List<Category> _cats = [];
  Object? _error;
  bool _loading = true;

  @override
  void onDataChanged() => _load();

  @override
  void initState() {
    super.initState();
    _load();
  }

  // "This week · Sep 22 – 28" / "This month · September"
  static String _periodLabel(AppLocalizations l, String period, DateTime start, DateTime end) => period == 'weekly'
      ? l.periodThisWeek('${DateFormat.MMMd().format(start)} – ${start.month == end.month ? DateFormat.d().format(end) : DateFormat.MMMd().format(end)}')
      : l.periodThisMonth(DateFormat.MMMM().format(start));

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([_repo.budgetProgress(), _repo.categories()]);
      if (!mounted) return;
      setState(() {
        _budgets = results[0] as List<({Budget budget, int spentFils, DateTime start, DateTime end})>;
        _cats = results[1] as List<Category>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _edit(Budget? existing) async {
    final r = await showDialog<Object>(
      context: context,
      builder: (_) => _BudgetDialog(existing: existing, cats: _cats),
    );
    if (r == _BudgetDialog.deleteResult && existing != null) await _delete(existing);
  }

  // #43: the entries it counts this period, largest first.
  void _openEntries(Budget b, DateTime start, DateTime end, Color color) => showPieDrilldown(
        context,
        kind: PieKind.budget,
        from: start,
        to: end,
        period: _periodLabel(context.l10n, b.period, start, end),
        slice: PieSlice(key: b.id, label: budgetLabel(context.l10n, b), fils: 0, color: color, categoryIds: b.categoryIds.toSet(), limitText: formatMoney(b.limitFils)),
        desktop: PlatformUi.isDesktop(context),
      );

  Future<bool> _confirmDelete(Budget b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.deleteBudgetTitle(budgetLabel(ctx.l10n, b))),
        content: Text(ctx.l10n.deleteBudgetBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.cancel)),
          FilledButton.tonal(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.l10n.delete, style: TextStyle(color: Theme.of(ctx).colorScheme.error))),
        ],
      ),
    );
    return ok == true;
  }

  /// [confirmed]: a swipe already asked (in confirmDismiss).
  Future<void> _delete(Budget b, {bool confirmed = false}) async {
    if (!confirmed && !await _confirmDelete(b)) return;
    try {
      await _repo.deleteBudget(b.id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.deleteFailed('$e'))));
      await _load(); // brings back a card a swipe took away
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final desktop = PlatformUi.isDesktop(context);
    final pad = PlatformUi.hPadding(context);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l.navBudgets), actions: const [AmountsButton(), SyncButton(), SettingsButton()]),
      floatingActionButton: desktop ? null : FloatingActionButton.extended(heroTag: null, onPressed: () => _edit(null), icon: const Icon(Icons.add), label: Text(l.newItem)),
      body: RefreshIndicator(
        onRefresh: () => _load(),
        child: _loading
            ? const LoadingView()
            : _error != null
                ? ErrorView(message: _error.toString(), onRetry: _load)
                : Column(children: [
                    if (desktop)
                      Padding(
                        padding: EdgeInsets.fromLTRB(pad, 8, pad, 0),
                        child: Row(children: [
                          Expanded(child: Text(l.activeBudgets(_budgets.length), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline))),
                          OutlinedButton.icon(onPressed: () => _edit(null), icon: const Icon(Icons.add, size: 18), label: Text(l.newBudget)),
                        ]),
                      ),
                    Expanded(
                      child: _budgets.isEmpty
                          ? Center(child: EmptyView(icon: Icons.dashboard_customize_outlined, title: l.noBudgets, subtitle: l.noBudgetsHint))
                          : ListView.builder(
                              padding: EdgeInsets.symmetric(horizontal: pad, vertical: 8),
                              itemCount: _budgets.length,
                              itemBuilder: (_, i) {
                                final p = _budgets[i];
                                final b = p.budget;
                                final color = parseHex(b.categoryColor) ?? theme.colorScheme.primary;
                                final spent = p.spentFils;
                                final ratio = b.limitFils > 0 ? (spent / b.limitFils).clamp(0.0, 1.5) : 0.0;
                                final over = spent > b.limitFils;

                                final card = Card(
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                  InkWell(
                                    onTap: () => _edit(b),
                                    onSecondaryTapDown: (_) => _delete(b),
                                    child: Padding(
                                      padding: EdgeInsets.all(desktop ? 20 : 14),
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Row(children: [
                                          CircleAvatar(radius: desktop ? 16 : 14, backgroundColor: color.withValues(alpha: 0.15), child: Icon(Icons.tag, size: 14, color: color)),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                              Text(budgetLabel(l, b), style: theme.textTheme.titleSmall),
                                              Text(_periodLabel(l, p.budget.period, p.start, p.end), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                                            ]),
                                          ),
                                          Text('${formatMoney(spent)} / ${formatMoney(b.limitFils)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: over ? theme.colorScheme.error : null)),
                                          if (desktop) ...[
                                            const SizedBox(width: 4),
                                            IconButton(icon: const Icon(Icons.edit_outlined, size: 18), tooltip: l.edit, visualDensity: VisualDensity.compact, onPressed: () => _edit(b)),
                                            IconButton(icon: Icon(Icons.delete_outline, size: 18, color: theme.colorScheme.error), tooltip: l.delete, visualDensity: VisualDensity.compact, onPressed: () => _delete(b)),
                                          ],
                                        ]),
                                        const SizedBox(height: 12),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: LinearProgressIndicator(
                                            minHeight: desktop ? 10 : 8,
                                            value: ratio.clamp(0.0, 1.0),
                                            backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                            color: over ? theme.colorScheme.error : color,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                          Text(over ? l.overBudgetBy(formatMoney(spent - b.limitFils)) : l.amountRemaining(formatMoney(b.limitFils - spent)), style: theme.textTheme.bodySmall?.copyWith(color: over ? theme.colorScheme.error : theme.colorScheme.outline)),
                                          // The real share: ratio is capped for the bar only.
                                          Text('${b.limitFils > 0 ? spent * 100 ~/ b.limitFils : 0}%', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                                        ]),
                                      ]),
                                    ),
                                  ),
                                  // Tapping the card edits it, as before; its entries open from here.
                                  const Divider(height: 1),
                                  InkWell(
                                    onTap: () => _openEntries(b, p.start, p.end, color),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(minHeight: 48),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: desktop ? 20 : 14),
                                        child: Row(children: [
                                          Expanded(child: Text(l.seeEntries, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary))),
                                          Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.primary),
                                        ]),
                                      ),
                                    ),
                                  ),
                                  ]),
                                );
                                if (desktop) return card;
                                return Dismissible(
                                  key: ValueKey(b.id),
                                  direction: DismissDirection.endToStart,
                                  background: const SwipeDeleteBackground(margin: EdgeInsets.symmetric(vertical: 6), radius: 12),
                                  // Asked before the card leaves: Cancel keeps it in place.
                                  confirmDismiss: (_) => _confirmDelete(b),
                                  onDismissed: (_) {
                                    setState(() => _budgets.remove(p));
                                    _delete(b, confirmed: true);
                                  },
                                  child: card,
                                );
                              },
                            ),
                    ),
                  ]),
      ),
    );
  }


}

// ── Dialog ────────────────────────────────────────────────────────────────

class _BudgetDialog extends StatefulWidget {
  final Budget? existing;
  final List<Category> cats;
  const _BudgetDialog({this.existing, required this.cats});

  /// Popped by the Delete button; the screen asks to confirm, then deletes.
  static const deleteResult = 'delete';

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  // Each ticked category counts only its own entries.
  late final Set<int> _picked = {...?widget.existing?.categoryIds};
  late final _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
  late final _amtCtrl = TextEditingController(text: widget.existing != null ? amountToInput(widget.existing!.limitFils) : '');
  late String _period = widget.existing?.period ?? 'monthly';
  bool _saving = false;
  final _formKey = GlobalKey<FormState>();
  // Errors show only after a save attempt, then update as the user types.
  var _autovalidate = AutovalidateMode.disabled;

  // Only expense categories make sense for budgets, parents then their
  // subcategories.
  late final List<Category> _cats = Category.tree([for (final c in widget.cats) if (c.type == 'expense') c]);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amtCtrl.dispose();
    super.dispose();
  }

  // Ticking a parent ticks its subcategories too, and unticking unticks
  // them: a shortcut only, each can still be changed on its own after.
  void _tick(Category c, bool on) => setState(() {
        for (final x in [c, ..._cats.where((x) => x.parentId == c.id)]) {
          on ? _picked.add(x.id) : _picked.remove(x.id);
        }
      });

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final fils = filsFromInput(_amtCtrl.text)!;
    // In list order, so the first (what 2.7.0 shows it under) is the top one.
    final ids = [for (final c in _cats) if (_picked.contains(c.id)) c.id];
    setState(() => _saving = true);
    try {
      final repo = FinanceRepo();
      if (widget.existing == null) {
        await repo.insertBudget(categoryIds: ids, limitFils: fils, period: _period, name: _nameCtrl.text);
      } else {
        await repo.updateBudget(widget.existing!.id, categoryIds: ids, limitFils: fils, period: _period, name: _nameCtrl.text);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.saveFailed('$e'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final all = _cats.isNotEmpty && _cats.every((c) => _picked.contains(c.id));
    return AlertDialog(
      title: Text(widget.existing == null ? l.newBudget : l.editBudget),
      content: SizedBox(
        // As wide as the screen allows, up to a dialog's width.
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidate,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: l.budgetNameOptional),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 60,
              ),
              const SizedBox(height: 8),
              AmountField(
                controller: _amtCtrl,
                autofocus: widget.existing == null,
                label: _period == 'weekly' ? l.weeklyLimit : l.monthlyLimit,
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'monthly', label: Text(l.freqMonthly)),
                  ButtonSegment(value: 'weekly', label: Text(l.freqWeekly)),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              // #43: a new limit doesn't rewrite the months before.
              if (widget.existing case final old?)
                ValueListenableBuilder(
                  valueListenable: _amtCtrl,
                  builder: (context, _, _) {
                    final fils = filsFromInput(_amtCtrl.text);
                    // What last month had: a change earlier this month already
                    // kept it, and a budget made this month had none.
                    final now = DateTime.now();
                    final last = old.limitSetFor(DateTime(now.year, now.month - 1));
                    if (fils == null || last.limitFils == null || (fils == old.limitFils && _period == old.period)) return const SizedBox.shrink();
                    final was = (last.period == 'weekly' ? l.budgetPerWeek : l.budgetPerMonth)(formatMoney(last.limitFils, showHidden: true));
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Icon(Icons.info_outline, size: 18, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(l.budgetLimitChangeHint(DateFormat.yMMMM().format(DateTime.now()), was), style: theme.textTheme.bodySmall)),
                      ]),
                    );
                  },
                ),
              const SizedBox(height: 16),
              FormField<void>(
                // Only what the list shows: one changed to income since
                // stays in _picked, hidden, and isn't saved.
                validator: (_) => _cats.any((c) => _picked.contains(c.id)) ? null : l.chooseCategories,
                builder: (field) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.categories, style: theme.textTheme.titleSmall),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(field.errorText!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                    ),
                  // A shortcut for ticking each one: what's saved is the list.
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.budgetAllCategories),
                    subtitle: Text(l.budgetAllCategoriesHint),
                    value: all,
                    onChanged: (on) {
                      setState(() => on ? _picked.addAll(_cats.map((c) => c.id)) : _picked.clear());
                      field.didChange(null);
                    },
                  ),
                  for (final c in _cats)
                    CheckboxListTile(
                      key: ValueKey('budget-cat-${c.id}'),
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsetsDirectional.only(start: c.parentId == null ? 0 : 24),
                      value: _picked.contains(c.id),
                      title: Text(c.name, overflow: TextOverflow.ellipsis),
                      onChanged: (on) {
                        _tick(c, on ?? false);
                        field.didChange(null);
                      },
                    ),
                ]),
              ),
            ]),
          ),
        ),
      ),
      actions: [
        // Mobile only: desktop cards already carry a trash icon.
        if (widget.existing != null && !PlatformUi.isDesktop(context))
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, _BudgetDialog.deleteResult),
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            child: Text(l.delete),
          ),
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l.save),
        ),
      ],
    );
  }
}
