import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/core/inference/padi_scan_service.dart';
import 'package:kodinganpadi/core/inference/prediction_postprocessor.dart';
import 'package:kodinganpadi/core/model/padi_model_contract.dart';
import 'package:kodinganpadi/features/scan/presentation/scan_page.dart';

import '../../../support/fixtures.dart';

class FakeScanService implements ScanService {
  FakeScanService({
    required this.contractValue,
    this.initializeError,
    this.analyzeError,
  });

  final PadiModelContract contractValue;
  final Object? initializeError;
  final Object? analyzeError;
  bool _ready = false;
  int analyzeCalls = 0;

  @override
  PadiModelContract? get contract => _ready ? contractValue : null;

  @override
  Duration? get loadDuration =>
      _ready ? const Duration(milliseconds: 640) : null;

  @override
  bool get isReady => _ready;

  @override
  Future<void> initialize() async {
    if (initializeError != null) {
      throw initializeError!;
    }
    _ready = true;
  }

  @override
  Future<ScanResult> analyze(Uint8List imageBytes) async {
    analyzeCalls++;
    if (analyzeError != null) {
      throw analyzeError!;
    }
    final postprocessor = PredictionPostprocessor(contractValue.thresholds);
    final logits = List<double>.filled(10, 0);
    logits[4] = 12;
    logits[1] = 4;
    logits[2] = 1;
    return ScanResult(
      prediction: postprocessor.process(logits),
      sourceWidth: 640,
      sourceHeight: 480,
      preprocessDuration: const Duration(milliseconds: 18),
      inferenceDuration: const Duration(milliseconds: 320),
      totalDuration: const Duration(milliseconds: 338),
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

  testWidgets('halaman scan menampilkan tombol galeri dan kamera', (
    tester,
  ) async {
    final service = FakeScanService(contractValue: contract);
    await tester.pumpWidget(
      PadiCareScanApp(
        service: service,
        imageBytesPicker: (source) async => Uint8List.fromList([1, 2, 3]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pilih dari Galeri'), findsOneWidget);
    expect(find.text('Ambil Foto'), findsOneWidget);
    expect(find.text('Model siap'), findsOneWidget);
  });

  testWidgets(
    'ambil foto kamera memanggil picker kamera dan menampilkan hasil',
    (tester) async {
      final service = FakeScanService(contractValue: contract);
      ScanImageSource? pickedSource;
      await tester.pumpWidget(
        PadiCareScanApp(
          service: service,
          imageBytesPicker: (source) async {
            pickedSource = source;
            return fixtureNamed('synthetic_rgb_640x480').imageBytes();
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ambil Foto'));
      await tester.pumpAndSettle();

      expect(pickedSource, ScanImageSource.camera);
      expect(service.analyzeCalls, 1);
      expect(find.text('DITERIMA'), findsOneWidget);
      expect(find.text('Sehat'), findsWidgets);
    },
  );

  testWidgets('galeri memilih gambar dan menampilkan hasil', (tester) async {
    final service = FakeScanService(contractValue: contract);
    ScanImageSource? pickedSource;
    await tester.pumpWidget(
      PadiCareScanApp(
        service: service,
        imageBytesPicker: (source) async {
          pickedSource = source;
          return fixtureNamed('synthetic_rgb_640x480').imageBytes();
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pilih dari Galeri'));
    await tester.pumpAndSettle();

    expect(pickedSource, ScanImageSource.gallery);
    expect(find.text('DITERIMA'), findsOneWidget);
  });
}
