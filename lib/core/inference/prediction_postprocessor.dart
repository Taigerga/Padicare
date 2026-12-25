import 'dart:math' as math;

import '../model/padi_model_config.dart';

/// Status keputusan akhir model, mengikuti `ml/reference/padi_infer.py`.
enum PredictionStatus {
  diterima('DITERIMA'),
  tidakYakin('TIDAK_YAKIN'),
  objekAsing('OBJEK_ASING'),
  bukanDaun('BUKAN_DAUN');

  const PredictionStatus(this.apiName);

  /// Nama status yang sama dengan kontrak Python/backend.
  final String apiName;
}

class ClassProbability {
  const ClassProbability({required this.index, required this.probability});

  final int index;
  final double probability;
}

class PredictionResult {
  PredictionResult({
    required List<double> logits,
    required List<double> probabilities,
    required this.top1,
    required List<ClassProbability> top3,
    required this.confidence,
    required this.energy,
    required this.status,
  }) : logits = List<double>.unmodifiable(logits),
       probabilities = List<double>.unmodifiable(probabilities),
       top3 = List<ClassProbability>.unmodifiable(top3);

  final List<double> logits;

  /// Probabilitas softmax setelah temperature scaling `softmax(logits / T)`.
  final List<double> probabilities;
  final int top1;
  final List<ClassProbability> top3;

  /// `max(p)` — skor keyakinan model, bukan akurasi diagnosis.
  final double confidence;

  /// Negative log-sum-exp dari logits mentah.
  final double energy;
  final PredictionStatus status;
}

/// Postprocessing logits -> probabilitas, Top-3, confidence, energy, status.
class PredictionPostprocessor {
  const PredictionPostprocessor(this.thresholds);

  final ThresholdsConfig thresholds;

  PredictionResult process(List<double> logits) {
    const expectedLength = LabelsConfig.expectedClassCount;
    if (logits.length != expectedLength) {
      throw ArgumentError.value(
        logits.length,
        'logits',
        'Panjang logits harus $expectedLength',
      );
    }
    for (final value in logits) {
      if (!value.isFinite) {
        throw ArgumentError.value(value, 'logits', 'Logits harus finite');
      }
    }

    final temperature = thresholds.temperature;
    var maxScaled = double.negativeInfinity;
    for (final value in logits) {
      final scaled = value / temperature;
      if (scaled > maxScaled) maxScaled = scaled;
    }
    final exps = List<double>.filled(expectedLength, 0);
    var sumExp = 0.0;
    for (var i = 0; i < expectedLength; i++) {
      final e = math.exp(logits[i] / temperature - maxScaled);
      exps[i] = e;
      sumExp += e;
    }
    final probabilities = List<double>.generate(
      expectedLength,
      (i) => exps[i] / sumExp,
      growable: false,
    );

    var top1 = 0;
    var confidence = probabilities[0];
    for (var i = 1; i < expectedLength; i++) {
      if (probabilities[i] > confidence) {
        top1 = i;
        confidence = probabilities[i];
      }
    }

    final order = List<int>.generate(expectedLength, (i) => i)
      ..sort((a, b) {
        final byProbability = probabilities[b].compareTo(probabilities[a]);
        if (byProbability != 0) return byProbability;
        return a.compareTo(b);
      });
    final topK = math.min(thresholds.topK, expectedLength);
    final top3 = [
      for (final index in order.take(topK))
        ClassProbability(index: index, probability: probabilities[index]),
    ];

    // Energy dihitung dari logits mentah (sebelum temperature scaling).
    var maxLogit = logits[0];
    for (var i = 1; i < expectedLength; i++) {
      if (logits[i] > maxLogit) maxLogit = logits[i];
    }
    var sumExpLogit = 0.0;
    for (final value in logits) {
      sumExpLogit += math.exp(value - maxLogit);
    }
    final energy = -(maxLogit + math.log(sumExpLogit));

    // Prioritas: BUKAN_DAUN > TIDAK_YAKIN > OBJEK_ASING > DITERIMA.
    var status = PredictionStatus.diterima;
    if (energy > thresholds.energyThreshold) {
      status = PredictionStatus.objekAsing;
    }
    if (confidence < thresholds.confidenceThreshold) {
      status = PredictionStatus.tidakYakin;
    }
    if (top1 == thresholds.negativeClassIndex) {
      status = PredictionStatus.bukanDaun;
    }

    return PredictionResult(
      logits: logits,
      probabilities: probabilities,
      top1: top1,
      top3: top3,
      confidence: confidence,
      energy: energy,
      status: status,
    );
  }
}
