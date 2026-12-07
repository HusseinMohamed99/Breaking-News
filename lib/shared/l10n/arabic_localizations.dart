import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Lightweight RTL localization delegates for `Locale('ar')` using Flutter's
/// built-in Material, Cupertino, and Widgets foundations with zero extra
/// packages.
class ArabicLocalizations {
  const ArabicLocalizations._();

  static const List<LocalizationsDelegate<dynamic>> delegates = [
    _ArabicMaterialLocalizationsDelegate(),
    _ArabicCupertinoLocalizationsDelegate(),
    _ArabicWidgetsLocalizationsDelegate(),
  ];
}

class _ArabicMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _ArabicMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture<MaterialLocalizations>(
        const DefaultMaterialLocalizations(),
      );

  @override
  bool shouldReload(_ArabicMaterialLocalizationsDelegate old) => false;
}

class _ArabicCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _ArabicCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture<CupertinoLocalizations>(
        const DefaultCupertinoLocalizations(),
      );

  @override
  bool shouldReload(_ArabicCupertinoLocalizationsDelegate old) => false;
}

class _ArabicWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _ArabicWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture<WidgetsLocalizations>(
        const _ArabicWidgetsLocalizations(),
      );

  @override
  bool shouldReload(_ArabicWidgetsLocalizationsDelegate old) => false;
}

class _ArabicWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const _ArabicWidgetsLocalizations();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}
