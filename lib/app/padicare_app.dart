import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/inference/padi_scan_service.dart';
import '../core/network/api_client.dart';
import '../core/network/api_config.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/register_page.dart';
import '../features/ai/presentation/ai_chat_page.dart';
import '../features/history/presentation/history_page.dart';
import '../features/onboarding/data/onboarding_repository.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/scan/presentation/debug_model_page.dart';
import '../features/scan/presentation/live_scan_page.dart';
import '../features/scan/presentation/scan_page.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/sync/data/sync_service.dart';
import 'home_shell.dart';
import 'providers.dart';
import 'theme/padicare_theme.dart';

class PadiCareApp extends ConsumerStatefulWidget {
  const PadiCareApp({
    super.key,
    required this.service,
    required this.imageBytesPicker,
    required this.settings,
    required this.onboarding,
    required this.db,
    required this.historySaver,
    required this.loadHistory,
    required this.deleteHistory,
    required this.clearHistory,
    this.apiConfig,
    this.sessionStore,
    this.syncService,
  });

  final ScanService service;
  final ImageBytesPicker imageBytesPicker;
  final SettingsRepository settings;
  final OnboardingRepository onboarding;
  final AppDatabase db;
  final ScanHistorySaver? historySaver;
  final Future<List<ScanHistoryEntry>> Function()? loadHistory;
  final Future<void> Function(String id)? deleteHistory;
  final Future<void> Function()? clearHistory;
  final ApiConfigRepository? apiConfig;
  final AuthSessionStore? sessionStore;
  final SyncService? syncService;

  @override
  ConsumerState<PadiCareApp> createState() => _PadiCareAppState();
}

class _PadiCareAppState extends ConsumerState<PadiCareApp> {
  late final GoRouter _router;

  Widget _shell(BuildContext context, int initialIndex) {
    return HomeShell(
      service: widget.service,
      imageBytesPicker: widget.imageBytesPicker,
      historySaver: widget.historySaver,
      loadHistory: widget.loadHistory,
      deleteHistory: widget.deleteHistory,
      clearHistory: widget.clearHistory,
      initialIndex: initialIndex,
      apiConfig: widget.apiConfig,
      sessionStore: widget.sessionStore,
      syncService: widget.syncService,
    );
  }

  Widget _loginPage(BuildContext context, GoRouterState state) {
    final apiConfig = widget.apiConfig;
    final sessionStore = widget.sessionStore;
    if (apiConfig == null || sessionStore == null) {
      return const _BackendNotConfiguredPage();
    }
    return LoginPage(apiConfig: apiConfig, sessionStore: sessionStore);
  }

  Widget _registerPage(BuildContext context, GoRouterState state) {
    final apiConfig = widget.apiConfig;
    final sessionStore = widget.sessionStore;
    if (apiConfig == null || sessionStore == null) {
      return const _BackendNotConfiguredPage();
    }
    return RegisterPage(apiConfig: apiConfig, sessionStore: sessionStore);
  }

  @override
  void initState() {
    super.initState();
    final done = widget.onboarding.isCompleted();
    _router = GoRouter(
      initialLocation: done ? '/scan' : '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => OnboardingPage(
            onDone: () async {
              await widget.onboarding.complete();
              if (context.mounted) context.go('/scan');
            },
          ),
        ),
        GoRoute(path: '/', redirect: (context, state) => '/scan'),
        GoRoute(path: '/home', builder: (context, state) => _shell(context, 0)),
        GoRoute(
          path: '/scan',
          builder: (context, state) => _shell(context, 1),
          routes: [
            GoRoute(
              path: 'live',
              builder: (context, state) => LiveScanPage(
                service: widget.service,
                historySaver: widget.historySaver,
              ),
            ),
            GoRoute(
              path: 'debug',
              builder: (context, state) => DebugModelPage(
                service: widget.service,
                imageBytesPicker: widget.imageBytesPicker,
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/catalog',
          builder: (context, state) => _shell(context, 2),
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => _shell(context, 3),
          routes: [
            GoRoute(
              path: 'detail',
              builder: (context, state) {
                final item = state.extra;
                if (item is! ScanHistoryEntry) {
                  return const Scaffold(
                    body: Center(child: Text('Data riwayat tidak ditemukan.')),
                  );
                }
                return HistoryDetailPage(item: item);
              },
            ),
          ],
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => _shell(context, 4),
          routes: [
            GoRoute(path: 'login', builder: _loginPage),
            GoRoute(path: 'register', builder: _registerPage),
          ],
        ),
        GoRoute(
          path: '/chat',
          builder: (context, state) {
            final apiConfig = widget.apiConfig;
            final sessionStore = widget.sessionStore;
            if (apiConfig == null || sessionStore == null) {
              return const _BackendNotConfiguredPage();
            }
            final extra = state.extra;
            final map = extra is Map
                ? extra.cast<String, dynamic>()
                : const <String, dynamic>{};
            return AiChatPage(
              apiConfig: apiConfig,
              sessionStore: sessionStore,
              initialMessage: map['initialMessage'] as String?,
              scanContext: (map['scanContext'] as Map?)
                  ?.cast<String, dynamic>(),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'PadiCare',
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      routerConfig: _router,
      theme: PadiCareTheme.light(),
      darkTheme: PadiCareTheme.dark(),
    );
  }
}

class _BackendNotConfiguredPage extends StatelessWidget {
  const _BackendNotConfiguredPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Konfigurasi backend belum tersedia.'),
        ),
      ),
    );
  }
}
