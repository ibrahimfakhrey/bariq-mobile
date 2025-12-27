import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static PreferencesService? _instance;
  late SharedPreferences _prefs;

  // Keys
  static const String _languageKey = 'language';
  static const String _firstLaunchKey = 'first_launch';
  static const String _lastSyncKey = 'last_sync';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _cachedUserKey = 'cached_user';

  PreferencesService._();

  static Future<PreferencesService> get instance async {
    if (_instance == null) {
      _instance = PreferencesService._();
      await _instance!._init();
    }
    return _instance!;
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Language
  Future<void> setLanguage(String languageCode) async {
    await _prefs.setString(_languageKey, languageCode);
  }

  String getLanguage() {
    return _prefs.getString(_languageKey) ?? 'ar';
  }

  // First Launch
  Future<void> setFirstLaunch(bool value) async {
    await _prefs.setBool(_firstLaunchKey, value);
  }

  bool isFirstLaunch() {
    return _prefs.getBool(_firstLaunchKey) ?? true;
  }

  // Last Sync
  Future<void> setLastSync(DateTime dateTime) async {
    await _prefs.setString(_lastSyncKey, dateTime.toIso8601String());
  }

  DateTime? getLastSync() {
    final value = _prefs.getString(_lastSyncKey);
    if (value != null) {
      return DateTime.parse(value);
    }
    return null;
  }

  // Notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setBool(_notificationsEnabledKey, enabled);
  }

  bool areNotificationsEnabled() {
    return _prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  // Cached User
  Future<void> setCachedUser(Map<String, dynamic> user) async {
    await _prefs.setString(_cachedUserKey, jsonEncode(user));
  }

  Map<String, dynamic>? getCachedUser() {
    final value = _prefs.getString(_cachedUserKey);
    if (value != null) {
      return jsonDecode(value) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> clearCachedUser() async {
    await _prefs.remove(_cachedUserKey);
  }

  // Clear all
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
