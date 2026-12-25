import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/core/database/app_database.dart';
import 'package:kodinganpadi/core/inference/padi_scan_service.dart';
import 'package:kodinganpadi/core/inference/prediction_postprocessor.dart';
import 'package:kodinganpadi/core/model/padi_model_contract.dart';
import 'package:kodinganpadi/features/history/data/history_repository.dart';

void main() {
  late AppDatabase db;
  late PadiModelContract contract;
  late HistoryRepository repo;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    contract = await PadiModelContract.loadFromAssets();
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = HistoryRepository(db: db);
  });

  tearDown(() async {
    await db.close();
  });

  test('simpan dan ambil riwayat scan', () async {
    final result = ScanResult(
      prediction: PredictionResult(
        logits: const [0, 0, 0, 0, 12, 0, 0, 0, 0, 0],
        probabilities: const [
          0.0,
          0.05,
          0.03,
          0.0,
          0.9,
          0.0,
          0.0,
          0.0,
          0.0,
          0.02,
        ],
        top1: 4,
        top3: const [
          ClassProbability(index: 4, probability: 0.9),
          ClassProbability(index: 1, probability: 0.05),
          ClassProbability(index: 2, probability: 0.03),
        ],
        confidence: 0.9,
        energy: -5.0,
        status: PredictionStatus.diterima,
      ),
      sourceWidth: 640,
      sourceHeight: 480,
      preprocessDuration: const Duration(milliseconds: 10),
      inferenceDuration: const Duration(milliseconds: 100),
      totalDuration: const Duration(milliseconds: 110),
    );

    await repo.saveScan(
      bytes: Uint8List.fromList([1, 2, 3]),
      source: 'gallery',
      result: result,
      contract: contract,
      storeImage: (_) async => '/tmp/test.jpg',
    );

    final items = await repo.list();
    expect(items, hasLength(1));
    expect(items.first.top1NameId, 'Sehat');
    expect(items.first.status, 'DITERIMA');
    expect(items.first.syncStatus, 'pending_sync');
  });
}
