import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  LocaleController._();
  static final instance = LocaleController._();

  Locale _locale = const Locale('hi', 'IN');
  Locale get locale => _locale;

  Future<void> load() async {
    final code = await SharedPreferencesAsync().getString('app_locale') ?? 'hi';
    _locale = Locale(code, 'IN');
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    await SharedPreferencesAsync().setString('app_locale', locale.languageCode);
    notifyListeners();
  }
}
