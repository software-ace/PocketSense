import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../utils/format.dart';

/// Light or dark, or the device's choice. Black is dark with a pure-black
/// background: AMOLED screens leave those pixels off.
enum AppTheme { system, light, dark, black }

/// How the Android home-screen widgets look (BalanceWidgets.kt has the same names).
enum WidgetStyle { leather, coins, lcd, receipt, plain }

/// App-wide preferences that aren't financial data (those live in the
/// encrypted database). Stored with shared_preferences.
class AppSettings {
  AppSettings._();

  static const _localeKey = 'locale';
  static const _onboardingKey = 'onboarding.step';
  static const _autoDirKey = 'autoBackup.dir';
  static const _autoLastKey = 'autoBackup.last';
  static const _autoErrorKey = 'autoBackup.error';
  static const _syncOnKey = 'sync.enabled';
  static const _syncNameKey = 'sync.name';
  static const _privateScreenKey = 'privateScreen';
  static const _hideAmountsKey = 'hideAmounts';
  static const _reminderAmountsKey = 'reminderAmounts';
  static const _widgetAmountsKey = 'widgetAmounts';
  static const _widgetStyleKey = 'widgetStyle';
  static const _appStyleKey = 'appStyle';
  static const _homeOrderKey = 'homeOrder';
  static const _defaultAccountKey = 'defaultAccount';
  static const _homeHiddenKey = 'homeHidden';
  static const _currencyKey = 'currency';
  static const _whatsNewKey = 'whatsNew.seen';
  static const _themeKey = 'theme';

  /// The chosen UI language, or null to follow the system.
  static final ValueNotifier<Locale?> locale = ValueNotifier(null);

  static final theme = ValueNotifier(AppTheme.system);

  /// First-run onboarding progress: 0 = choose data, 1 = security, 2 = done.
  /// Saved per step, so closing the app mid-way resumes where it stopped
  /// (and "Start fresh" isn't offered again after an import).
  static int onboardingStep = 0;
  static const onboardingDone = 2;

  /// Automatic backup: the folder (null = off), the day of the last
  /// successful backup (yyyy-MM-dd), and why the last attempt failed.
  static final autoBackup = ValueNotifier<({String? dir, String? last, String? error})>((dir: null, last: null, error: null));

  /// Sync with paired devices on the local network: on or off (off by
  /// default), and the name other devices see this one by.
  static final sync = ValueNotifier<({bool enabled, String name})>((enabled: false, name: ''));

  /// Android: hide the app in recent apps and block screenshots and screen
  /// recordings. On by default; MainActivity starts with it on, so it holds
  /// before this is even read.
  static final privateScreen = ValueNotifier(true);

  /// Amounts show as ••• until revealed with the eye (AmountPrivacy). On by
  /// default, after an update too.
  static final hideAmounts = ValueNotifier(true);

  /// Amounts in reminder notifications: off, as they show outside the app.
  static final reminderAmounts = ValueNotifier(false);

  /// Android: home-screen widgets show amounts, not •••. Off by default.
  static final widgetAmounts = ValueNotifier(false);
  static final widgetStyle = ValueNotifier(WidgetStyle.leather);
  /// The app's own look; the same five as the widgets, Plain by default.
  static final appStyle = ValueNotifier(WidgetStyle.plain);

  /// The account new entries go into on this device, by uid; null is Cash
  /// (or the first open account). Per device: two people sharing data can
  /// each keep their own.
  static final defaultAccount = ValueNotifier<String?>(null);

  /// What Home shows, in order, and what of it is hidden: everything, in
  /// [HomeSection]'s order, until changed in Settings → Home page.
  static final homeLayout = ValueNotifier<({List<HomeSection> order, Set<HomeSection> hidden})>(
      (order: HomeSection.values, hidden: const {}));

  /// What amounts are shown in (JOD until chosen). Mirrors [appCurrency],
  /// which the formatting functions read.
  static final currency = ValueNotifier(appCurrency);

  /// The build whose "What's new" was last shown (or skipped, on a fresh
  /// install); null before that existed.
  static int? whatsNewSeen;
  static const _window = MethodChannel('pocketsense/window');

  static final _prefs = SharedPreferencesAsync();

  static Future<void> load() async {
    try {
      final code = await _prefs.getString(_localeKey);
      locale.value = AppLocalizations.supportedLocales.where((l) => l.languageCode == code).firstOrNull;
      theme.value = AppTheme.values.asNameMap()[await _prefs.getString(_themeKey)] ?? AppTheme.system;
      onboardingStep = await _prefs.getInt(_onboardingKey) ?? 0;
      autoBackup.value = (
        dir: await _prefs.getString(_autoDirKey),
        last: await _prefs.getString(_autoLastKey),
        error: await _prefs.getString(_autoErrorKey),
      );
      sync.value = (enabled: await _prefs.getBool(_syncOnKey) ?? false, name: await _prefs.getString(_syncNameKey) ?? '');
      privateScreen.value = await _prefs.getBool(_privateScreenKey) ?? true;
      hideAmounts.value = await _prefs.getBool(_hideAmountsKey) ?? true;
      reminderAmounts.value = await _prefs.getBool(_reminderAmountsKey) ?? false;
      widgetAmounts.value = await _prefs.getBool(_widgetAmountsKey) ?? false;
      widgetStyle.value = WidgetStyle.values.asNameMap()[await _prefs.getString(_widgetStyleKey)] ?? WidgetStyle.leather;
      appStyle.value = WidgetStyle.values.asNameMap()[await _prefs.getString(_appStyleKey)] ?? WidgetStyle.plain;
      defaultAccount.value = await _prefs.getString(_defaultAccountKey);
      homeLayout.value = homeLayoutFrom(await _prefs.getStringList(_homeOrderKey), await _prefs.getStringList(_homeHiddenKey));
      currency.value = appCurrency = Currency.byCode(await _prefs.getString(_currencyKey)) ?? currencies.first;
      whatsNewSeen = await _prefs.getInt(_whatsNewKey);
      if (!privateScreen.value) await _applyPrivateScreen();
    } catch (_) {
      // Unreadable preferences: follow the system language, show onboarding.
    }
  }

  static Future<void> setOnboardingStep(int step) async {
    onboardingStep = step;
    await _prefs.setInt(_onboardingKey, step);
  }

  static Future<void> setAutoBackupDir(String? dir) async {
    autoBackup.value = (dir: dir, last: null, error: null);
    for (final k in [_autoDirKey, _autoLastKey, _autoErrorKey]) {
      await _prefs.remove(k);
    }
    if (dir != null) await _prefs.setString(_autoDirKey, dir);
  }

  /// Records a backup attempt: [last] on success, [error] on failure.
  static Future<void> setAutoBackupResult({String? last, String? error}) async {
    final v = autoBackup.value;
    autoBackup.value = (dir: v.dir, last: last ?? v.last, error: error);
    if (last != null) await _prefs.setString(_autoLastKey, last);
    error == null ? await _prefs.remove(_autoErrorKey) : await _prefs.setString(_autoErrorKey, error);
  }

  static Future<void> setSync({bool? enabled, String? name}) async {
    sync.value = (enabled: enabled ?? sync.value.enabled, name: name ?? sync.value.name);
    if (enabled != null) await _prefs.setBool(_syncOnKey, enabled);
    if (name != null) await _prefs.setString(_syncNameKey, name);
  }

  static Future<void> setWhatsNewSeen(int build) async {
    whatsNewSeen = build;
    await _prefs.setInt(_whatsNewKey, build);
  }

  static Future<void> setCurrency(Currency c) async {
    currency.value = appCurrency = c;
    await _prefs.setString(_currencyKey, c.code);
  }

  static Future<void> setPrivateScreen(bool on) async {
    privateScreen.value = on;
    await _prefs.setBool(_privateScreenKey, on);
    await _applyPrivateScreen();
  }

  static Future<void> setHideAmounts(bool on) async {
    hideAmounts.value = on;
    await _prefs.setBool(_hideAmountsKey, on);
  }

  /// The saved names, read back: unknown ones (from a newer app) are
  /// dropped, and sections added since are shown, where they'd be by default.
  @visibleForTesting
  static ({List<HomeSection> order, Set<HomeSection> hidden}) homeLayoutFrom(List<String>? order, List<String>? hidden) {
    final byName = HomeSection.values.asNameMap();
    final saved = [...{for (final n in order ?? const <String>[]) ?byName[n]}];
    // A section added since goes right after the one before it in the
    // default order (Accounts under Totals), else first.
    for (final (i, s) in HomeSection.values.indexed) {
      if (saved.contains(s)) continue;
      final before = i == 0 ? -1 : saved.indexOf(HomeSection.values[i - 1]);
      saved.insert(before + 1, s);
    }
    return (
      order: saved,
      hidden: {for (final n in hidden ?? const <String>[]) ?byName[n]},
    );
  }

  static Future<void> setHomeLayout(List<HomeSection> order, Set<HomeSection> hidden) async {
    homeLayout.value = (order: order, hidden: hidden);
    await _prefs.setStringList(_homeOrderKey, [for (final s in order) s.name]);
    await _prefs.setStringList(_homeHiddenKey, [for (final s in hidden) s.name]);
  }

  static Future<void> setDefaultAccount(String uid) async {
    defaultAccount.value = uid;
    await _prefs.setString(_defaultAccountKey, uid);
  }

  static Future<void> setReminderAmounts(bool on) async {
    reminderAmounts.value = on;
    await _prefs.setBool(_reminderAmountsKey, on);
  }

  static Future<void> setWidgetAmounts(bool on) async {
    widgetAmounts.value = on;
    await _prefs.setBool(_widgetAmountsKey, on);
  }

  static Future<void> setWidgetStyle(WidgetStyle value) async {
    widgetStyle.value = value;
    await _prefs.setString(_widgetStyleKey, value.name);
  }

  static Future<void> setAppStyle(WidgetStyle value) async {
    appStyle.value = value;
    await _prefs.setString(_appStyleKey, value.name);
  }

  static Future<void> _applyPrivateScreen() async {
    if (defaultTargetPlatform == TargetPlatform.android) await _window.invokeMethod('setSecure', privateScreen.value);
  }

  static Future<void> setTheme(AppTheme value) async {
    theme.value = value;
    await _prefs.setString(_themeKey, value.name);
  }

  static Future<void> setLocale(Locale? value) async {
    locale.value = value;
    if (value == null) {
      await _prefs.remove(_localeKey);
    } else {
      await _prefs.setString(_localeKey, value.languageCode);
    }
  }

  /// Keeps intl (money and date formatting) in step with the UI language.
  /// Numbers use Latin digits in Arabic too, as Jordanian banks and shops
  /// print them. Flutter's Arabic date symbols ask for Arabic-Indic digits,
  /// so that is switched off explicitly.
  static void applyToIntl(Locale resolved) {
    final code = resolved.languageCode;
    DateFormat.useNativeDigitsByDefaultFor(code, false);
    Intl.defaultLocale = code;
  }
}

/// What Home can show, in its default order.
enum HomeSection { totals, accounts, loans, circles, daily, category, merchant, monthTotals, monthly, budgets, pace, weekday, recent }

/// Rail tabs on the desktop, so Home and its settings leave them out there.
const desktopTabSections = {HomeSection.loans, HomeSection.circles, HomeSection.accounts};

/// Whole features, not just cards: hiding one also drops its desktop rail
/// tab, and on a phone its card is the only way in. Their data, calendar
/// items and reminders stay.
const featureSections = {HomeSection.loans, HomeSection.circles};
