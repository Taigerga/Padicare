import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/padicare_app.dart';
import 'app/providers.dart';
import 'core/database/app_database.dart';
import 'core/inference/padi_scan_service.dart';
import 'core/network/api_client.dart';
import 'core/network/api_config.dart';
import 'features/auth/domain/auth_state.dart';
import 'features/history/data/history_repository.dart';
import 'features/onboarding/data/onboarding_repository.dart';
import 'features/scan/presentation/scan_page.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/sync/data/sync_service.dart';

Future<Uint8List?> pickImageFromDevice(ScanImageSource source) async {
  final picker = ImagePicker();
  final imageSource = switch (source) {
    ScanImageSource.gallery => ImageSource.gallery,
    ScanImageSource.camera => ImageSource.camera,
  };
  final file = await picker.pickImage(
    source: imageSource,
    maxWidth: 2048,
    maxHeight: 2048,
    imageQuality: 95,
  );
  if (file == null) return null;
  return file.readAsBytes();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsRepository(prefs);
  final onboarding = OnboardingRepository(prefs);
  final apiConfig = ApiConfigRepository(prefs);
  final sessionStore = AuthSessionStore(prefs);
  final db = AppDatabase();
  final history = HistoryRepository(db: db);
  final service = PadiScanService();
  final syncService = SyncService(
    apiConfig: apiConfig,
    session: sessionStore,
    loadHistory: history.list,
  );

  Future<String> storeImage(Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final scansDir = Directory(p.join(dir.path, 'scans'));
    if (!scansDir.existsSync()) scansDir.createSync(recursive: true);
    final file = File(
      p.join(scansDir.path, '${DateTime.now().millisecondsSinceEpoch}.jpg'),
    );
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  final initialTheme = settings.loadThemeMode();
  runApp(
    ProviderScope(
      overrides: [
        themeModeProvider.overrideWith((ref) => initialTheme),
        authStateProvider.overrideWith(
          (ref) => AuthState(
            isLoggedIn: sessionStore.isLoggedIn,
            email: sessionStore.email,
            name: sessionStore.name,
            role: sessionStore.role,
          ),
        ),
        scanServiceProvider.overrideWithValue(service),
        historyRepositoryProvider.overrideWithValue(history),
        settingsRepositoryProvider.overrideWithValue(settings),
        onboardingRepositoryProvider.overrideWithValue(onboarding),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: PadiCareApp(
        service: service,
        imageBytesPicker: pickImageFromDevice,
        settings: settings,
        onboarding: onboarding,
        db: db,
        historySaver:
            ({required bytes, required source, required result}) async {
              final contract = service.contract;
              if (contract == null) return;
              await history.saveScan(
                bytes: bytes,
                source: source,
                result: result,
                contract: contract,
                storeImage: storeImage,
              );
            },
        loadHistory: history.list,
        deleteHistory: history.delete,
        clearHistory: history.clear,
        apiConfig: apiConfig,
        sessionStore: sessionStore,
        syncService: syncService,
      ),
    ),
  );
}
