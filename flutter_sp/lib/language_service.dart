import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static final ValueNotifier<String> languageNotifier = ValueNotifier<String>(
    'en',
  );

  // This map will store the parsed strings from the active .arb file
  static Map<String, dynamic> _localizedStrings = {};

  // Simple getter for UI layers
  static String getString(String key) {
    return _localizedStrings[key] ?? key;
  }

  // Modified Initialize: Fetches string preference, then loads the matching file asset
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('app_lang') ?? 'en';
    languageNotifier.value = savedLang;

    await loadLanguageFile(savedLang);
  }

  // Reads the actual .json text file and parses it into a usable map
  static Future<void> loadLanguageFile(String langCode) async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/l10n/app_$langCode.json',
      );
      _localizedStrings = json.decode(jsonString);
    } catch (e) {
      // Fallback to English if the asset parsing fails
      final String jsonString = await rootBundle.loadString(
        'assets/l10n/app_en.json',
      );
      _localizedStrings = json.decode(jsonString);
    }
  }

  // Updates language state, switches files, and commits to Shared Preferences
  static Future<void> changeLanguage(String langCode) async {
    await loadLanguageFile(langCode); // Parse new file first

    final prefs = await SharedPreferences.getInstance();
    languageNotifier.value = langCode;
    await prefs.setString('app_lang', langCode);
  }
}
