import 'package:flutter/widgets.dart';
import 'app_localizations.dart';

extension LocalizationExtension on BuildContext {
  String tr(String key, {Map<String, String>? params}) =>
      AppLocalizations.of(this).tr(key, params: params);
}
