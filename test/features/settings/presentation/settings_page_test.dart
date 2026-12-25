import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/app/providers.dart';
import 'package:kodinganpadi/core/network/api_client.dart';
import 'package:kodinganpadi/core/network/api_config.dart';
import 'package:kodinganpadi/features/settings/data/settings_repository.dart';
import 'package:kodinganpadi/features/settings/presentation/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ThemeHarness extends ConsumerWidget {
  const _ThemeHarness({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return MaterialApp(
      themeMode: mode,
      theme: ThemeData(useMaterial3: true),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      home: child,
    );
  }
}

void main() {
  late SharedPreferences prefs;
  late SettingsRepository settings;
  late ApiConfigRepository apiConfig;
  late AuthSessionStore session;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    settings = SettingsRepository(prefs);
    apiConfig = ApiConfigRepository(prefs);
    session = AuthSessionStore(prefs);
  });

  testWidgets(
    'Pengaturan memakai tombol Login/Register terpisah dan pilihan tema berpindah',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            themeModeProvider.overrideWith((ref) => ThemeMode.light),
            settingsRepositoryProvider.overrideWithValue(settings),
          ],
          child: _ThemeHarness(
            child: SettingsPage(
              service: null,
              apiConfig: apiConfig,
              sessionStore: session,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Register'), findsOneWidget);
      expect(find.text('Email'), findsNothing);
      expect(find.text('Password'), findsNothing);

      var segmented = tester.widget<SegmentedButton<ThemeMode>>(
        find.byType(SegmentedButton<ThemeMode>),
      );
      expect(segmented.selected, {ThemeMode.light});

      await tester.tap(find.text('Gelap'));
      await tester.pumpAndSettle();

      segmented = tester.widget<SegmentedButton<ThemeMode>>(
        find.byType(SegmentedButton<ThemeMode>),
      );
      expect(segmented.selected, {ThemeMode.dark});
      expect(settings.loadThemeMode(), ThemeMode.dark);

      final context = tester.element(find.byType(SettingsPage));
      expect(Theme.of(context).brightness, Brightness.dark);
    },
  );
}
