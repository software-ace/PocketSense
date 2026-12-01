import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/data/repo.dart';
import 'package:pocket_sense/models/models.dart';
import 'package:pocket_sense/screens/transactions_screen.dart';
import 'package:pocket_sense/utils/loose_text.dart';
import 'package:pocket_sense/widgets/description_field.dart';

import 'helpers/screen_with_db.dart';

// The entry form suggests descriptions from your own past entries.
void main() {
  final repo = FinanceRepo();

  test('Arabic letter forms, diacritics and letter case match loosely', () {
    expect(looseText('أرز'), looseText('ارز'));
    expect(looseText('إيجار'), looseText('ايجار'));
    expect(looseText('قهوةٌ'), looseText('قهوه'));
    expect(looseText('مستشفى'), looseText('مستشفي'));
    expect(looseText(' Eggs '), 'eggs');
  });

  group('ranking', () {
    DescriptionSuggestion s(String text, {String type = 'expense', int uses = 1}) => DescriptionSuggestion(text: text, type: type)..uses = uses;
    // Newest first, as the query gives them.
    final all = [s('Fresh eggs', uses: 9), s('Eggplant', uses: 2), s('Eggs', uses: 12), s('Legume'), s('Eggnog', type: 'income'), s('Egg tart')];
    List<String> match(String typed) => [for (final m in DescriptionField.match(all, 'expense', typed)) m.text];

    test('a word starting with it first, then the most used, then the newest; three at most; of the type only', () {
      expect(match('eg'), ['Eggs', 'Fresh eggs', 'Eggplant'], reason: 'Legume only has it inside a word; Egg tart is used least');
      expect(match('egu'), ['Legume']);
      expect(DescriptionField.match(all, 'income', 'eg').map((m) => m.text), ['Eggnog']);
    });

    test('nothing for nothing typed, or once it is one exactly', () {
      expect(match(''), isEmpty);
      expect(match('eggs'), isEmpty);
      expect(match('EGGS '), isEmpty);
    });
  });

  group('from your entries', () {
    late LocalStore store;
    setUp(() async {
      store = await LocalStore.openInMemoryForTest(seed: true);
      LocalStore.overrideInstanceForTest(store);
    });
    Future<int> cat(String name) async => (await repo.categories()).firstWhere((c) => c.name == name).id;

    test("each once, as last typed, counted, with its last entry's category and merchant; the app's own names left out", () async {
      final groceries = await cat('Groceries'), dining = await cat('Dining Out');
      Future<void> add(String d, DateTime day, {int? category, String? merchant}) =>
          repo.insertTransaction(amountFils: 1000, type: 'expense', date: day, description: d, categoryId: category, merchant: merchant);
      await add('eggs', DateTime(2026, 11, 1), category: dining, merchant: 'Reem');
      await add('Eggs ', DateTime(2026, 11, 20), category: groceries, merchant: 'Carrefour');
      await add('أرز', DateTime(2026, 11, 2));
      await add('ارز', DateTime(2026, 11, 3));
      await add('', DateTime(2026, 11, 4));
      await repo.insertLoan(person: 'Omar', direction: 'lent', amountFils: 5000, date: DateTime(2026, 11, 5), description: 'Payment for Omar');
      await store.insertRow('transactions', {'uid': 'rec:x:2026-11-01', 'amount_fils': 1, 'type': 'expense', 'date': '2026-11-06', 'description': 'Rent (recurring)'});

      final all = await repo.descriptionSuggestions();
      expect(all.map((s) => (s.text, s.uses)), [('Eggs', 2), ('ارز', 2)], reason: 'newest first, typed as last time');
      expect((all.first.categoryId, all.first.merchant), (groceries, 'Carrefour'));
    });
  });

  group('the form', () {
    setUp(useSeededTestDb);
    final desc = find.widgetWithText(TextField, 'Description (optional)');
    final row = find.descendant(of: find.byType(DescriptionField), matching: find.text('Groceries · Carrefour'));
    final merchant = find.widgetWithText(TextField, 'Merchant (optional)');

    Future<void> openWith(WidgetTester tester, {String? merchantOf}) async {
      await tester.runAsync(() async {
        final groceries = (await repo.categories()).firstWhere((c) => c.name == 'Groceries').id;
        await repo.insertTransaction(amountFils: 2350, type: 'expense', date: DateTime(2026, 11, 20), description: 'Eggs', categoryId: groceries, merchant: 'Carrefour');
      });
      await pumpScreenWithDb(tester, const TransactionsScreen());
      await tester.tap(find.text('Add'));
      await settleWithDb(tester);
    }

    String? category(WidgetTester tester) => tester.widget<DropdownButtonFormField<int>>(find.byType(DropdownButtonFormField<int>).last).initialValue == null
        ? null
        : 'set';

    testWidgets('picking one fills in its category and merchant, says so, and leaves the amount', (tester) async {
      await openWith(tester);
      await tester.enterText(desc, 'eg');
      await tester.pump();
      expect(row, findsOneWidget);

      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(desc).controller!.text, 'Eggs');
      expect(tester.widget<TextField>(merchant).controller!.text, 'Carrefour');
      expect(category(tester), 'set');
      expect(find.text('Category and merchant from your last “Eggs”'), findsOneWidget);
      expect(row, findsNothing, reason: 'it is one exactly now');
      expect(find.widgetWithText(TextField, 'Amount').evaluate().isEmpty || tester.widget<TextField>(find.widgetWithText(TextField, 'Amount')).controller!.text.isEmpty, isTrue);
    });

    testWidgets("what's already chosen stays; only empty fields are filled", (tester) async {
      await openWith(tester);
      await tester.enterText(merchant, 'Cozmo');
      await tester.enterText(desc, 'eg');
      await tester.pump();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(merchant).controller!.text, 'Cozmo');
      expect(find.text('Category from your last “Eggs”'), findsOneWidget);
    });

    testWidgets("its ✕ clears the description and what it filled in, but not what was changed since", (tester) async {
      await openWith(tester);
      await tester.enterText(desc, 'eg');
      await tester.pump();
      expect(find.byTooltip('Clear, with what it filled in'), findsNothing, reason: 'nothing picked yet');
      await tester.tap(row);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear, with what it filled in'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(desc).controller!.text, isEmpty);
      expect(tester.widget<TextField>(merchant).controller!.text, isEmpty);
      expect(category(tester), isNull);
      expect(find.byTooltip('Clear, with what it filled in'), findsNothing);

      // Picked again, then the merchant changed by hand: the ✕ keeps it.
      await tester.enterText(desc, 'eg');
      await tester.pump();
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.enterText(merchant, 'Safeway');
      await tester.tap(find.byTooltip('Clear, with what it filled in'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(merchant).controller!.text, 'Safeway');
      expect(category(tester), isNull);
    });

    testWidgets('typing after picking takes the ✕ away: the text is yours again', (tester) async {
      await openWith(tester);
      await tester.enterText(desc, 'eg');
      await tester.pump();
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.enterText(desc, 'Eggs and milk');
      await tester.pump();
      expect(find.byTooltip('Clear, with what it filled in'), findsNothing);
      expect(find.text('Category and merchant from your last “Eggs”'), findsNothing);
    });

    testWidgets("the merchant's ✕ clears the merchant only, a suggested one too", (tester) async {
      await openWith(tester);
      expect(find.byTooltip('Clear merchant'), findsNothing, reason: 'empty');
      await tester.enterText(desc, 'eg');
      await tester.pump();
      await tester.tap(row);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Clear merchant'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(merchant).controller!.text, isEmpty);
      expect(tester.widget<TextField>(desc).controller!.text, 'Eggs');
      expect(category(tester), 'set');
      expect(find.byTooltip('Clear merchant'), findsNothing);
    });

    testWidgets("picking again replaces what the first pick filled in, not what's chosen", (tester) async {
      await tester.runAsync(() async {
        final groceries = (await repo.categories()).firstWhere((c) => c.name == 'Groceries').id;
        await repo.insertTransaction(amountFils: 900, type: 'expense', date: DateTime(2026, 11, 10), description: 'Eggplant', categoryId: groceries, merchant: 'Cozmo');
        await repo.insertTransaction(amountFils: 500, type: 'expense', date: DateTime(2026, 11, 11), description: 'Egg tart');
      });
      await openWith(tester);
      await tester.enterText(desc, 'eg');
      await tester.pump();
      await tester.tap(row);
      await tester.pumpAndSettle();

      await tester.enterText(desc, 'eggp');
      await tester.pump();
      await tester.tap(find.descendant(of: find.byType(DescriptionField), matching: find.text('Groceries · Cozmo')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(merchant).controller!.text, 'Cozmo', reason: "Eggplant's, not the earlier Eggs'");
      expect(find.text('Category and merchant from your last “Eggplant”'), findsOneWidget);

      // One with neither takes back the earlier pick's.
      await tester.enterText(desc, 'egg t');
      await tester.pump();
      await tester.tap(find.descendant(of: find.byType(DescriptionField), matching: find.text('Egg tart')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(merchant).controller!.text, isEmpty);
      expect(category(tester), isNull);
    });
  });
}
