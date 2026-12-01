import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';
import '../utils/loose_text.dart';

/// The entry form's Description. As you type, it suggests up to three
/// descriptions from your own entries of [type], each with the category and
/// merchant it was last filed under; picking one fills it in and calls
/// [onPicked], which returns what to say about the fields it filled (shown
/// under the field until the text changes). Until then an ✕ clears the
/// description and calls [onCleared], to take back what was filled.
class DescriptionField extends StatefulWidget {
  const DescriptionField({super.key, required this.controller, required this.type, required this.cats, required this.onPicked, required this.onCleared});

  final TextEditingController controller;
  final String type;
  final List<Category> cats;
  final String? Function(DescriptionSuggestion picked) onPicked;
  final VoidCallback onCleared;

  /// The suggestions for [typed]: a word starting with it first, then
  /// anywhere in it; then the most used, then the most recent ([all] is
  /// newest first). None once [typed] is one of them exactly.
  static List<DescriptionSuggestion> match(List<DescriptionSuggestion> all, String type, String typed) {
    final q = looseText(typed);
    if (q.isEmpty) return const [];
    final mine = [for (final s in all) if (s.type == type) s];
    if (mine.any((s) => looseText(s.text) == q)) return const [];
    final found = <({DescriptionSuggestion s, int rank, int order})>[];
    for (final (i, s) in mine.indexed) {
      final text = looseText(s.text);
      if (!text.contains(q)) continue;
      found.add((s: s, rank: text.split(RegExp(r'\s+')).any((w) => w.startsWith(q)) ? 0 : 1, order: i));
    }
    found.sort((a, b) => a.rank != b.rank ? a.rank - b.rank : (a.s.uses != b.s.uses ? b.s.uses - a.s.uses : a.order - b.order));
    return [for (final f in found.take(3)) f.s];
  }

  @override
  State<DescriptionField> createState() => _DescriptionFieldState();
}

class _DescriptionFieldState extends State<DescriptionField> {
  List<DescriptionSuggestion> _all = const [];
  // A suggestion was picked, and the text hasn't changed since.
  bool _picked = false;
  String? _filled;

  @override
  void initState() {
    super.initState();
    FinanceRepo().descriptionSuggestions().then((s) {
      if (mounted) setState(() => _all = s);
    }).catchError((_) {});
  }

  // The typed part in bold, where the loose form lines up letter for letter
  // with the text (no dropped diacritics).
  Widget _title(String text, String typed, TextStyle? style) {
    final loose = looseText(text), q = looseText(typed);
    final at = loose.indexOf(q);
    if (at < 0 || loose.length != text.length) return Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    return Text.rich(
      TextSpan(style: style, children: [
        TextSpan(text: text.substring(0, at)),
        TextSpan(text: text.substring(at, at + q.length), style: const TextStyle(fontWeight: FontWeight.w700)),
        TextSpan(text: text.substring(at + q.length)),
      ]),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  void _pick(DescriptionSuggestion s) {
    widget.controller.value = TextEditingValue(text: s.text, selection: TextSelection.collapsed(offset: s.text.length));
    final said = widget.onPicked(s);
    setState(() {
      _picked = true;
      _filled = said;
    });
  }

  void _clear() {
    widget.controller.clear();
    setState(() {
      _picked = false;
      _filled = null;
    });
    widget.onCleared();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final names = {for (final c in widget.cats) c.id: c.name};
    final matches = DescriptionField.match(_all, widget.type, widget.controller.text);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: widget.controller,
        onChanged: (_) => setState(() {
          _picked = false;
          _filled = null;
        }),
        decoration: InputDecoration(
          labelText: l.descriptionOptional,
          helperText: _filled,
          suffixIcon: _picked ? IconButton(icon: const Icon(Icons.close), tooltip: l.clearSuggestion, onPressed: _clear) : null,
        ),
      ),
      for (final s in matches)
        ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.history, size: 18),
          title: _title(s.text, widget.controller.text, theme.textTheme.bodyLarge),
          subtitle: () {
            final what = [?names[s.categoryId], ?s.merchant];
            return what.isEmpty ? null : Text(what.join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis);
          }(),
          onTap: () => _pick(s),
        ),
    ]);
  }
}
