import 'package:material_ui/material_ui.dart';
import 'package:pocket_sense/l10n/l10n.dart';
import 'package:pocket_sense/settings/app_settings.dart';

/// A MaterialApp with the app's localizations, for widget tests.
Widget localizedApp(Widget home, {Locale locale = const Locale('en')}) {
  AppSettings.applyToIntl(locale);
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: appLocalizationsDelegates,
    home: home,
  );
}
