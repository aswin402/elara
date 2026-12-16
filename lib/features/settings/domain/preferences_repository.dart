import '../../../shared/models/user_preferences.dart';

abstract interface class PreferencesRepository {
  Future<UserPreferences> loadPreferences();
  Future<void> savePreferences(UserPreferences preferences);
}
