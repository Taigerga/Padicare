import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/app/providers.dart';
import 'package:kodinganpadi/core/network/api_client.dart';
import 'package:kodinganpadi/core/network/api_config.dart';
import 'package:kodinganpadi/features/auth/domain/auth_state.dart';
import 'package:kodinganpadi/features/auth/presentation/auth_ui.dart';
import 'package:kodinganpadi/features/auth/presentation/login_page.dart';
import 'package:kodinganpadi/features/auth/presentation/register_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ApiConfigRepository apiConfig;
  late AuthSessionStore session;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    apiConfig = ApiConfigRepository(prefs);
    session = AuthSessionStore(prefs);
  });

  testWidgets('LoginPage menampilkan validasi kosong dan format email', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => const AuthState.guest()),
        ],
        child: MaterialApp(
          home: LoginPage(apiConfig: apiConfig, sessionStore: session),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'bukan-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'rahasia');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Format email tidak valid.'), findsOneWidget);
  });

  testWidgets('LoginPage menolak form bila sudah login', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(
            (ref) => const AuthState(
              isLoggedIn: true,
              email: 'budi@contoh.com',
              name: 'Budi',
              role: 'USER',
            ),
          ),
        ],
        child: MaterialApp(
          home: LoginPage(apiConfig: apiConfig, sessionStore: session),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Anda sudah login'), findsOneWidget);
    expect(find.textContaining('Login sebagai Budi'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('RegisterPage memvalidasi field dan konfirmasi password', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => const AuthState.guest()),
        ],
        child: MaterialApp(
          home: RegisterPage(apiConfig: apiConfig, sessionStore: session),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Daftar & Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
    expect(find.text('Konfirmasi password wajib diisi.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Budi');
    await tester.enterText(find.byType(TextFormField).at(1), 'budi@contoh.com');
    await tester.enterText(find.byType(TextFormField).at(2), '12345678');
    await tester.enterText(find.byType(TextFormField).at(3), '87654321');
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar & Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi password tidak sama.'), findsOneWidget);
  });

  test('authErrorMessage menerjemahkan error koneksi', () {
    expect(
      authErrorMessage(Exception('SocketException: Connection refused')),
      contains('Tidak dapat terhubung ke server'),
    );
    expect(
      authErrorMessage(Exception('Email atau password salah')),
      'Email atau password salah',
    );
  });
}
