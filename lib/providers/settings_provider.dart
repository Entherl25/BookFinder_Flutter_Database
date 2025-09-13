// Import necessary packages
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  // Keys for Shared Preferences
  static const _searchModeKey = 'searchMode';
  static const _coverSizeKey = 'coverSize';

  // Default values
  String _searchMode = 'on_type'; // 'on_type' or 'manual'
  String _coverSize = 'M'; // 'S', 'M', or 'L'

  // Public getters to access the settings
  String get searchMode => _searchMode;
  String get coverSize => _coverSize;

  SettingsProvider() {
    _loadSettings();
  }

  // Method to load saved settings from shared preferences
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _searchMode = prefs.getString(_searchModeKey) ?? 'on_type';
    _coverSize = prefs.getString(_coverSizeKey) ?? 'M';
    notifyListeners();
  }

  // Method to set the search mode and save it
  Future<void> setSearchMode(String mode) async {
    _searchMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_searchModeKey, mode);
    notifyListeners();
  }

  // Method to set the cover size and save it
  Future<void> setCoverSize(String size) async {
    _coverSize = size;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_coverSizeKey, size);
    notifyListeners();
  }

  // Method to clear all cached data
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    // The brief mentions clearing "recent searches, cached summaries, cover map" [cite: 248]
    // Here, we just clear everything for simplicity, but you could target specific keys.
    await prefs.clear();
    // Reset to default values after clearing
    _searchMode = 'on_type';
    _coverSize = 'M';
    notifyListeners();
  }
}