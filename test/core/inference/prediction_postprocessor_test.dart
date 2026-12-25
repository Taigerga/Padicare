import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/core/inference/prediction_postprocessor.dart';
import 'package:kodinganpadi/core/model/padi_model_contract.dart';

import '../../support/fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ThresholdsConfig thresholds;
  late PredictionPostprocessor postprocessor;

  setUpAll(() async {
    final contract = await PadiModelContract.loadFromAssets();
    thresholds = contract.thresholds;
    postprocessor = PredictionPostprocessor(thresholds);
  });

  test('logits fixture nyata menghasilkan top1, top3, confidence, energy, status sesuai Python', () {
    for (final name in ['kelas_00', 'kelas_04', 'kelas_09']) {
      final expected = fixtureNamed(name).expectedJson();
      final logits = (expected['logits'] as List<dynamic>)
          .map((v) => (v as num).toDouble())
          .toList();

      final result = postprocessor.process(logits);

      expect(result.top1, expected['top1'], reason: name);
      expect(
        result.top3.map((p) => p.index).toList(),
        expected['top3'],
        reason: name,
      );
      expect(
        result.confidence,
        closeTo((expected['confidence'] as num).toDouble(), 1e-6),
        reason: name,
      );
      expect(
        result.energy,
        closeTo((expected['energy'] as num).toDouble(), 1e-6),
        reason: name,
      );
      expect(result.status.apiName, expected['status'], reason: name);

      final expectedProbs = (expected['probabilities'] as List<dynamic>)
          .map((v) => (v as num).toDouble())
          .toList();
      for (var i = 0; i < 10; i++) {
        expect(result.probabilities[i], closeTo(expectedProbs[i], 1e-6));
      }
      expect(
        result.probabilities.fold<double>(0, (a, b) => a + b),
        closeTo(1.0, 1e-9),
      );
    }
  });

  test('logits tinggi yang jelas diterima menjadi DITERIMA', () {
    final logits = List<double>.filled(10, 0);
    logits[4] = 10;
    final result = postprocessor.process(logits);

    expect(result.top1, 4);
    expect(result.status, PredictionStatus.diterima);
    expect(result.status.apiName, 'DITERIMA');
    expect(result.confidence, greaterThanOrEqualTo(0.795));
  });

  test('confusion rendah diprioritaskan sebagai TIDAK_YAKIN meski energy juga melewati ambang', () {
    final result = postprocessor.process(List<double>.filled(10, 0));

    expect(result.energy, greaterThan(-2.7554872035980225));
    expect(result.confidence, lessThan(0.795));
    expect(result.status, PredictionStatus.tidakYakin);
    expect(result.status.apiName, 'TIDAK_YAKIN');
  });

  test(
    'prediksi bukan_daun diprioritaskan di atas TIDAK_YAKIN dan OBJEK_ASING',
    () {
      final logits = List<double>.filled(10, 0);
      logits[9] = 0.2;
      final result = postprocessor.process(logits);

      expect(result.top1, 9);
      expect(result.confidence, lessThan(0.795));
      expect(result.energy, greaterThan(-2.7554872035980225));
      expect(result.status, PredictionStatus.bukanDaun);
      expect(result.status.apiName, 'BUKAN_DAUN');
    },
  );

  test(
    'confidence tinggi tetapi energy di atas ambang menjadi OBJEK_ASING',
    () {
      final logits = List<double>.filled(10, -5.8);
      logits[0] = 0.5;
      final result = postprocessor.process(logits);

      expect(result.top1, 0);
      expect(result.confidence, greaterThanOrEqualTo(0.795));
      expect(result.energy, greaterThan(-2.7554872035980225));
      expect(result.status, PredictionStatus.objekAsing);
      expect(result.status.apiName, 'OBJEK_ASING');
    },
  );

  test('probabilitas memakai temperature scaling softmax(logits / T)', () {
    final logits = [for (var i = 0; i < 10; i++) math.sin(i.toDouble())];
    final result = postprocessor.process(logits);
    final scaled = logits
        .map((v) => v / thresholds.temperature)
        .toList(growable: false);
    final maxScaled = scaled.reduce(math.max);
    final exps = scaled.map((v) => math.exp(v - maxScaled)).toList();
    final sum = exps.fold<double>(0, (a, b) => a + b);
    for (var i = 0; i < 10; i++) {
      expect(result.probabilities[i], closeTo(exps[i] / sum, 1e-12));
    }
  });
}
