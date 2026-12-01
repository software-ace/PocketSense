import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'app_localizations.dart';

export 'app_localizations.dart';

/// The app's translations, with Material's, Cupertino's and the widgets'.
/// Not [AppLocalizations.localizationsDelegates]: gen-l10n still puts
/// flutter_localizations' Material and Cupertino delegates there, which the
/// material_ui and cupertino_ui widgets don't read, so Arabic would have
/// none.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

extension L10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Localized names for the starter categories, keyed like `defaultCategories`.
Map<String, String> starterCategoryNames(AppLocalizations l) => {
      'groceries': l.catGroceries,
      'dining': l.catDining,
      'coffee': l.catCoffee,
      'transport': l.catTransport,
      'housing': l.catHousing,
      'utilities': l.catUtilities,
      'entertainment': l.catEntertainment,
      'shopping': l.catShopping,
      'health': l.catHealth,
      'subscriptions': l.catSubscriptions,
      'otherExpense': l.catOtherExpense,
      'salary': l.catSalary,
      'freelance': l.catFreelance,
      'otherIncome': l.catOtherIncome,
      'loansPaid': l.catLoansPaid,
      'loansReceived': l.catLoansReceived,
      'circlePayments': l.catCirclePayments,
      'circlePayouts': l.catCirclePayouts,
      'fuel': l.catFuel,
      'taxi': l.catTaxi,
      'parking': l.catParking,
      'carMaintenance': l.catCarMaintenance,
      'rent': l.catRent,
      'homeMaintenance': l.catHomeMaintenance,
      'electricity': l.catElectricity,
      'water': l.catWater,
      'internet': l.catInternet,
      'phone': l.catPhone,
      'doctor': l.catDoctor,
      'pharmacy': l.catPharmacy,
      'clothes': l.catClothes,
      'electronics': l.catElectronics,
      'bonus': l.catBonus,
    };

/// Every default name each starter category has had, in every language
/// (lower-cased), keyed like `defaultCategories`. A category still called
/// one of these hasn't been renamed by the user.
Map<String, Set<String>> starterCategoryDefaultNames() {
  final result = <String, Set<String>>{};
  for (final locale in AppLocalizations.supportedLocales) {
    for (final e in starterCategoryNames(lookupAppLocalizations(locale)).entries) {
      (result[e.key] ??= {}).add(e.value.toLowerCase());
    }
  }
  return result;
}

/// The language the app runs in: the one chosen in Settings, else the
/// device's when it's supported, else English. (Not the first supported
/// locale: that list is alphabetical, so a German or French phone would
/// get Arabic.)
Locale resolveAppLocale(Locale? chosen, Locale? device) =>
    chosen ??
    AppLocalizations.supportedLocales.firstWhere((s) => s.languageCode == device?.languageCode,
        orElse: () => const Locale('en'));
