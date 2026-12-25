import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/features/settings/data/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('settings menyimpan dan memuat theme mode', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = SettingsRepository(prefs);

    expect(repo.loadThemeMode(), ThemeMode.system);
    await repo.saveThemeMode(ThemeMode.dark);
    expect(repo.loadThemeMode(), ThemeMode.dark);
  });
}
