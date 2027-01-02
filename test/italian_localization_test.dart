import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:pocket_sense/l10n/l10n.dart';
import 'package:pocket_sense/settings/language_picker.dart';

import 'helpers/localized_app.dart';

void main() {
  test('Italian translations include categories and plural forms', () {
    final it = lookupAppLocalizations(const Locale('it'));
    expect(languageNames['it'], 'Italiano');
    expect(it.catGroceries, 'Spesa alimentare');
    expect(it.activeBudgets(0), 'Nessun budget attivo');
    expect(it.activeBudgets(1), '1 budget attivo');
    expect(it.activeBudgets(3), '3 budget attivi');
    expect(starterCategoryDefaultNames()['groceries'], contains('spesa alimentare'));
  });

  testWidgets('Italian delegates load and use left-to-right layout', (tester) async {
    await tester.pumpWidget(localizedApp(Builder(builder: (context) {
      expect(MaterialLocalizations.of(context).cancelButtonLabel, isNotEmpty);
      expect(Directionality.of(context), TextDirection.ltr);
      return Text(context.l10n.settings);
    }), locale: const Locale('it')));
    await tester.pumpAndSettle();
    expect(find.text('Impostazioni'), findsOneWidget);
  });
}
