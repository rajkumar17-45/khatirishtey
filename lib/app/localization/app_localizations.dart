import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;
  late Map<String, dynamic> _translations;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const supportedLocales = [Locale('hi', 'IN'), Locale('en', 'IN')];

  Future<bool> load() async {
    final data = await rootBundle.loadString(
      'assets/lang/${locale.languageCode}.json',
    );
    _translations = json.decode(data) as Map<String, dynamic>;
    return true;
  }

  String tr(String key, {Map<String, String>? params}) {
    var value = _translations[key] as String? ?? key;
    params?.forEach((name, replacement) {
      value = value.replaceAll('{$name}', replacement);
    });
    return value;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['hi', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final result = AppLocalizations(locale);
    await result.load();
    return result;
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
