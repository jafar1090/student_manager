import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static SharedPreferences? _prefs;

  // Keys
  static const String _lastSearchQueryKey = 'last_search_query';
  static const String _sortPreferenceKey = 'sort_preference';
  static const String _filterCourseKey = 'filter_course';
  static const String _filterBloodGroupKey = 'filter_blood_group';
  static const String _themeKey = 'theme_mode';

  // Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('PreferencesService not initialized');
    }
    return _prefs!;
  }

  // Last search query
  static String getLastSearchQuery() {
    return prefs.getString(_lastSearchQueryKey) ?? '';
  }

  static Future<void> setLastSearchQuery(String query) async {
    await prefs.setString(_lastSearchQueryKey, query);
  }

  // Sort preference (name_asc, name_desc, age_asc, age_desc)
  static String getSortPreference() {
    return prefs.getString(_sortPreferenceKey) ?? 'name_asc';
  }

  static Future<void> setSortPreference(String preference) async {
    await prefs.setString(_sortPreferenceKey, preference);
  }

  // Filter course
  static String getFilterCourse() {
    return prefs.getString(_filterCourseKey) ?? '';
  }

  static Future<void> setFilterCourse(String course) async {
    await prefs.setString(_filterCourseKey, course);
  }

  // Filter blood group
  static String getFilterBloodGroup() {
    return prefs.getString(_filterBloodGroupKey) ?? '';
  }

  static Future<void> setFilterBloodGroup(String bloodGroup) async {
    await prefs.setString(_filterBloodGroupKey, bloodGroup);
  }

  // Theme mode
  static bool isDarkMode() {
    return prefs.getBool(_themeKey) ?? false;
  }

  static Future<void> setDarkMode(bool isDark) async {
    await prefs.setBool(_themeKey, isDark);
  }

  // Clear all preferences
  static Future<void> clearAll() async {
    await prefs.clear();
  }
}
