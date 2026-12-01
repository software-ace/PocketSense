import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_sense/data/backup.dart';
import 'package:pocket_sense/data/local_store.dart';
import 'package:pocket_sense/screens/recurring_screen.dart';

import 'helpers/localized_app.dart';
import 'helpers/screen_with_db.dart';

// The desktop table's column titles wrap in their cells instead of running
// over them, as «الاستحقاق التالي» did with the demo data at 1280×800.
void main() {
  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets('the desktop Recurring table fits the demo data at 1280×800 (${locale.languageCode})', (tester) async {
      await tester.runAsync(() async {
        final store = await LocalStore.openInMemoryForTest();
        LocalStore.overrideInstanceForTest(store);
        await Backup.import(store, File('docs/demo-backup.json').readAsStringSync());
      });
      tester.view.physicalSize = const Size(1920, 1200);
      tester.view.devicePixelRatio = 1.5;
      addTearDown(tester.view.reset);
      // Sideways only: the test font's square letters wrap the countdowns
      // onto more lines than real fonts do, so rows run over at the bottom
      // here and not in the app.
      final sideways = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (d) {
        final text = d.exceptionAsString();
        if (text.contains('on the right') || text.contains('on the left')) sideways.add(text);
      };
      addTearDown(() => FlutterError.onError = previous);
      await tester.pumpWidget(localizedApp(const RecurringScreen(), locale: locale));
      await settleWithDb(tester);
      FlutterError.onError = previous;
      expect(find.byType(DataTable), findsOneWidget);
      expect(sideways, isEmpty);
    });
  }
}
