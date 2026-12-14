import 'package:material_ui/material_ui.dart';

enum AppLanguage { arabic, english }

extension AppLanguageX on AppLanguage {
  Locale get locale => Locale(this == AppLanguage.arabic ? 'ar' : 'en');

  bool get isArabic => this == AppLanguage.arabic;

  String choose(String arabic, String english) => isArabic ? arabic : english;
}
