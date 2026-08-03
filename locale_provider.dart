import 'package:flutter/material.dart';
import '../../data/local/hive_service.dart';

class LocaleProvider extends ChangeNotifier {
  late Locale _locale;
  final HiveService _hiveService;
  bool _isInitialized = false;

  LocaleProvider({required HiveService hiveService})
    : _hiveService = hiveService,
      _locale = const Locale('en');

  Locale get locale => _locale;
  bool get isInitialized => _isInitialized;

  /// Initialize locale from saved preference
  Future<void> initialize() async {
    try {
      final savedLanguage = _hiveService.getLanguagePreference();
      if (savedLanguage != null) {
        _locale = Locale(savedLanguage);
      } else {
        _locale = const Locale('en');
      }
    } catch (_) {
      _locale = const Locale('en');
    }
    _isInitialized = true;
    notifyListeners();
  }

  /// Toggle between English and Swahili
  Future<void> toggleLocale() async {
    _locale = _locale.languageCode == 'en'
        ? const Locale('sw')
        : const Locale('en');

    // Persist to Hive
    await _hiveService.saveLanguagePreference(_locale.languageCode);
    notifyListeners();
  }

  /// Set locale to a specific language
  Future<void> setLocale(Locale newLocale) async {
    _locale = newLocale;

    // Persist to Hive
    await _hiveService.saveLanguagePreference(_locale.languageCode);
    notifyListeners();
  }
}
