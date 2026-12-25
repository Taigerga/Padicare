import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/app/home_shell.dart';
import 'package:kodinganpadi/app/providers.dart';
import 'package:kodinganpadi/core/database/app_database.dart';
import 'package:kodinganpadi/core/inference/padi_scan_service.dart';
import 'package:kodinganpadi/core/inference/prediction_postprocessor.dart';
import 'package:kodinganpadi/core/model/padi_model_contract.dart';
import 'package:kodinganpadi/features/auth/domain/auth_state.dart';
import 'package:material_ui/material_ui.dart';

class _FakeScanService implements ScanService {
  _FakeScanService(this.contractValue);
  final PadiModelContract contractValue;
  bool _ready = false;

  @override
  PadiModelContract? get contract => _ready ? contractValue : null;

  @override
  Duration? get loadDuration =>
      _ready ? const Duration(milliseconds: 10) : null;

  @override
  bool get isReady => _ready;

  @override
  Future<void> initialize() async {
    _ready = true;
  }

  @override
  Future<ScanResult> analyze(Uint8List imageBytes) async {
    final postprocessor = PredictionPostprocessor(contractValue.thresholds);
    final logits = List<double>.filled(10, 0);
    logits[4] = 12;
    logits[1] = 4;
    logits[2] = 1;
    return ScanResult(
      prediction: postprocessor.process(logits),
      sourceWidth: 640,
      sourceHeight: 480,
      preprocessDuration: const Duration(milliseconds: 1),
      inferenceDuration: const Duration(milliseconds: 2),
      totalDuration: const Duration(milliseconds: 3),
    );
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PadiModelContract contract;

  setUpAll(() async {
    contract = await PadiModelContract.loadFromAssets();
  });

  Future<void> pumpShell(WidgetTester tester, {required AuthState auth}) async {
    final service = _FakeScanService(contract);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStateProvider.overrideWith((ref) => auth)],
        child: MaterialApp(
          home: HomeShell(
            service: service,
            imageBytesPicker: (source) async => null,
            loadHistory: () async => const <ScanHistoryEntry>[],
            initialIndex: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Beranda menampilkan Mode: Login saat sesi aktif', (
    tester,
  ) async {
    await pumpShell(
      tester,
      auth: const AuthState(
        isLoggedIn: true,
        email: 'budi@contoh.com',
        name: 'Budi',
        role: 'USER',
      ),
    );

    expect(find.text('Mode: Login'), findsOneWidget);
    expect(find.textContaining('Login sebagai Budi'), findsOneWidget);
    expect(find.text('Mode: Tamu'), findsNothing);
  });

  testWidgets('Beranda menampilkan Mode: Tamu saat belum login', (
    tester,
  ) async {
    await pumpShell(tester, auth: const AuthState.guest());

    expect(find.text('Mode: Tamu'), findsOneWidget);
    expect(find.text('Mode: Login'), findsNothing);
  });

  testWidgets('Tab lain baru dibangun saat pertama kali dibuka', (
    tester,
  ) async {
    await pumpShell(
      tester,
      auth: const AuthState(
        isLoggedIn: true,
        email: 'budi@contoh.com',
        name: 'Budi',
      ),
    );

    expect(find.text('Scan Daun Padi'), findsNothing);
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();

    expect(find.text('Scan Daun Padi'), findsOneWidget);
    expect(find.text('Pilih dari Galeri'), findsOneWidget);
  });

  testWidgets(
    'Navbar berurutan Beranda, Katalog, Scan, Riwayat, Pengaturan dan bisa pindah tab',
    (tester) async {
      await pumpShell(tester, auth: const AuthState.guest());

      final labels = ['Beranda', 'Katalog', 'Scan', 'Riwayat', 'Pengaturan'];
      final xs = <double>[];
      for (final label in labels) {
        final finder = find.text(label);
        expect(finder, findsOneWidget, reason: 'label $label harus ada');
        xs.add(tester.getCenter(finder).dx);
      }
      for (var i = 1; i < xs.length; i++) {
        expect(xs[i], greaterThan(xs[i - 1]));
      }

      // Tombol Scan melayang di atas label navbar lainnya.
      expect(
        tester.getCenter(find.text('Scan')).dy,
        lessThan(tester.getCenter(find.text('Beranda')).dy),
      );

      await tester.tap(find.text('Katalog'));
      await tester.pumpAndSettle();
      expect(find.text('Katalog Penyakit & Kondisi'), findsOneWidget);
    },
  );
}
