import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/inference/padi_scan_service.dart';
import '../features/auth/domain/auth_state.dart';
import '../features/history/data/history_repository.dart';
import '../features/onboarding/data/onboarding_repository.dart';
import '../features/settings/data/settings_repository.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
final authStateProvider = StateProvider<AuthState>(
  (ref) => const AuthState.guest(),
);
final scanServiceProvider = Provider<ScanService>(
  (ref) => throw UnimplementedError('scanServiceProvider must be overridden'),
);
final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => throw UnimplementedError(),
);
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError(),
);
final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => throw UnimplementedError(),
);
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError(),
);
