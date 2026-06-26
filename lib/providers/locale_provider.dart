import 'package:flutter/material.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('mk');

  Locale get locale => _locale;
  bool get isMk => _locale.languageCode == 'mk';

  void toggleLocale() {
    _locale = isMk ? const Locale('en') : const Locale('mk');
    notifyListeners();
  }

  void setLocale(Locale locale) {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
  }
}
