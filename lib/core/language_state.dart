import 'package:flutter/foundation.dart';

enum AppLanguage { english, kiswahili }

/// Holds the active language and exposes [t] for string lookups.
/// A minimal hand-rolled i18n layer — enough to make the EN/SW toggle on
/// the landing screen actually change displayed text. For a production
/// app, replace with `flutter_localizations` + `.arb` files; the [t]
/// call sites below would stay identical (`t('search_hint')`), so this
/// is a real migration path, not a dead end.
class LanguageState extends ChangeNotifier {
  AppLanguage _language = AppLanguage.english;

  AppLanguage get language => _language;

  void setLanguage(AppLanguage lang) {
    _language = lang;
    notifyListeners();
  }

  String t(String key) {
    final table = _language == AppLanguage.english ? _en : _sw;
    return table[key] ?? _en[key] ?? key;
  }

  static const Map<String, String> _en = {
    'app_tagline': 'Trusted agriculture marketplace',
    'log_in': 'Log in',
    'sign_up': 'Sign up',
    'search_hint': 'Find land, inputs, or produce',
    'role_land_leaser': 'Land leaser',
    'role_farmer': 'Farmer',
    'role_buyer': 'Buyer',
    'role_seller': 'Seller',
    'trust_verified': 'Verified listings',
    'trust_secure': 'Secure payments',
    'trust_direct': 'Direct contact',
    'how_it_works': 'How it works',
    'step_register': 'Register',
    'step_verify': 'Get verified',
    'step_connect': 'Connect',
    'nav_home': 'Home',
    'nav_land': 'Land',
    'nav_dashboard': 'Dashboard',
    'nav_soko': 'Soko',
    'nav_more': 'More',
  };

  static const Map<String, String> _sw = {
    'app_tagline': 'Soko la kilimo linaloaminika',
    'log_in': 'Ingia',
    'sign_up': 'Jisajili',
    'search_hint': 'Tafuta ardhi, pembejeo, au mazao',
    'role_land_leaser': 'Mwenye ardhi',
    'role_farmer': 'Mkulima',
    'role_buyer': 'Mnunuzi',
    'role_seller': 'Muuzaji',
    'trust_verified': 'Orodha zilizothibitishwa',
    'trust_secure': 'Malipo salama',
    'trust_direct': 'Mawasiliano ya moja kwa moja',
    'how_it_works': 'Jinsi inavyofanya kazi',
    'step_register': 'Jisajili',
    'step_verify': 'Thibitishwa',
    'step_connect': 'Unganisha',
    'nav_home': 'Nyumbani',
    'nav_land': 'Ardhi',
    'nav_dashboard': 'Dashibodi',
    'nav_soko': 'Soko',
    'nav_more': 'Zaidi',
  };
}
