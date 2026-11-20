import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';

/// App-wide settings: language and whether onboarding is finished.
///
/// It's a ChangeNotifier: when something changes it calls notifyListeners(),
/// and every screen that used `context.watch<AppSettings>()` rebuilds.
class AppSettings extends ChangeNotifier {
  AppSettings(this._prefs);

  final SharedPreferences _prefs;

  static const _languageKey = 'app_language';
  static const _onboardingKey = 'onboarding_done';

  /// 'en', 'ur', or null if the user hasn't picked one yet.
  String? get language => _prefs.getString(_languageKey);

  /// Language to use for the screens ('en' until the user picks one).
  String get lang => language ?? 'en';

  /// Button and screen words in the current language.
  AppStrings get strings => AppStrings(lang);

  /// True once the user has finished the Get Started + overview screens.
  bool get onboardingDone => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> setLanguage(String code) async {
    await _prefs.setString(_languageKey, code);
    notifyListeners();
  }

  Future<void> finishOnboarding() async {
    await _prefs.setBool(_onboardingKey, true);
    notifyListeners();
  }
}
