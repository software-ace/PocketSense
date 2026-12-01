import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/security/app_lock.dart';
import 'package:pocket_sense/settings/app_settings.dart';
import 'package:pocket_sense/shell.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'helpers/localized_app.dart';
import 'helpers/screen_with_db.dart';

void main() {
  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    AppLock.instance = AppLock(store: MemorySecretStore());
    await useSeededTestDb();
  });

  // Every tab stays mounted, so their floating buttons must not share the
  // default hero tag, or pushing any route (e.g. Settings) throws.
  testWidgets('a route can be pushed over the phone tabs', (tester) async {
    // Phone layout, a little wider than pumpScreenWithDb's so Home's stat
    // cards fit the test font.
    tester.view.physicalSize = const Size(1600, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(localizedApp(const Shell()));
    await settleWithDb(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await settleWithDb(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Loans and Accounts are rail tabs on the desktop only', (tester) async {
    tester.view.physicalSize = const Size(2800, 1800); // 1400 × 900: the rail
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(localizedApp(const Shell()));
    await settleWithDb(tester);
    final rail = find.byType(NavigationRail);
    for (final label in ['Loans', 'Accounts']) {
      await tester.tap(find.descendant(of: rail, matching: find.text(label)));
      await settleWithDb(tester);
      expect(find.widgetWithText(AppBar, label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);

    // Narrowed to a phone while on Accounts: Home, and only the 4 phone tabs.
    tester.view.physicalSize = const Size(1600, 2400);
    await settleWithDb(tester);
    expect(tester.takeException(), isNull);
    final bar = tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
    expect(bar.items, hasLength(4));
    expect(bar.currentIndex, 0);
  });

  testWidgets('a feature switched off leaves the rail, and if it was open, Home shows', (tester) async {
    tester.view.physicalSize = const Size(2800, 1800); // 1400 × 900: the rail
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(() => AppSettings.homeLayout.value = (order: HomeSection.values, hidden: const {}));
    await tester.pumpWidget(localizedApp(const Shell()));
    await settleWithDb(tester);
    final rail = find.byType(NavigationRail);
    await tester.tap(find.descendant(of: rail, matching: find.text('Savings circles')));
    await settleWithDb(tester);

    AppSettings.homeLayout.value = (order: HomeSection.values, hidden: featureSections);
    await settleWithDb(tester);
    expect(find.descendant(of: rail, matching: find.text('Loans')), findsNothing);
    expect(find.descendant(of: rail, matching: find.text('Savings circles')), findsNothing);
    expect(tester.widget<NavigationRail>(rail).selectedIndex, 0, reason: 'Home');

    // Back on, from Home: Home stays, not the tab that was open before.
    AppSettings.homeLayout.value = (order: HomeSection.values, hidden: const {});
    await settleWithDb(tester);
    expect(tester.widget<NavigationRail>(rail).selectedIndex, 0, reason: 'still Home');
    AppSettings.homeLayout.value = (order: HomeSection.values, hidden: featureSections);
    await settleWithDb(tester);

    // Accounts, after the hidden tabs, still opens.
    await tester.tap(find.descendant(of: rail, matching: find.text('Accounts')));
    await settleWithDb(tester);
    expect(find.widgetWithText(AppBar, 'Accounts'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
