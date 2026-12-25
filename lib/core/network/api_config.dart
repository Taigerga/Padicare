import 'package:shared_preferences/shared_preferences.dart';

class ApiConfigRepository {
  ApiConfigRepository(this._prefs);
  final SharedPreferences _prefs;

  static const _baseUrlKey = 'backend_base_url';
  static const _onlineEnabledKey = 'online_sync_enabled';
  static const _aiConsentKey = 'ai_consent_enabled';

  String loadBaseUrl() =>
      _prefs.getString(_baseUrlKey) ?? 'http://10.0.2.2:3000/api/v1';
  Future<void> saveBaseUrl(String value) =>
      _prefs.setString(_baseUrlKey, value.trim());

  bool loadOnlineEnabled() => _prefs.getBool(_onlineEnabledKey) ?? false;
  Future<void> saveOnlineEnabled(bool value) =>
      _prefs.setBool(_onlineEnabledKey, value);

  bool loadAiConsent() => _prefs.getBool(_aiConsentKey) ?? false;
  Future<void> saveAiConsent(bool value) =>
      _prefs.setBool(_aiConsentKey, value);
}
