import 'package:flutter/material.dart';
import '../services/app_storage_service.dart';

class LanguageProvider with ChangeNotifier {
  static const String _storageKey = 'language';
  static const Set<String> _supportedCodes = {'ar', 'en'};

  Locale _locale = const Locale('ar');

  LanguageProvider() {
    _restore();
  }

  Locale get locale => _locale;

  bool get isArabic => _locale.languageCode == 'ar';

  void _restore() {
    final saved = AppStorageService.instance.readMap(_storageKey);
    final code = saved?['languageCode']?.toString();
    if (code != null && _supportedCodes.contains(code)) {
      _locale = Locale(code);
    }
  }

  void _persist() {
    AppStorageService.instance.scheduleSave(_storageKey, () => {
      'languageCode': _locale.languageCode,
    });
  }

  void setLocale(Locale locale) {
    final normalizedCode =
        _supportedCodes.contains(locale.languageCode) ? locale.languageCode : 'ar';
    final nextLocale = Locale(normalizedCode);
    if (_locale == nextLocale) return;
    _locale = nextLocale;
    _persist();
    notifyListeners();
  }

  void toggleLanguage() {
    _locale = _locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    _persist();
    notifyListeners();
  }
}
