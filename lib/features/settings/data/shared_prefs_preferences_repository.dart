import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/models/user_preferences.dart';
import '../domain/preferences_repository.dart';

class SharedPrefsPreferencesRepository implements PreferencesRepository {
  SharedPrefsPreferencesRepository(this._prefs);

  static const String _storageKey = 'elara_user_preferences_v1';

  final SharedPreferences _prefs;

  @override
  Future<UserPreferences> loadPreferences() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const UserPreferences();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserPreferences.fromJson(map);
    } catch (_) {
      return const UserPreferences();
    }
  }

  @override
  Future<void> savePreferences(UserPreferences preferences) async {
    final encoded = jsonEncode(preferences.toJson());
    await _prefs.setString(_storageKey, encoded);
  }
}
