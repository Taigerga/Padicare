import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'padi_model_config.dart';

export 'padi_model_config.dart';

/// Kontrak metadata model PadiCare yang dibaca dari `assets/models/*.json`.
///
/// Urutan kelas, preprocessing, threshold, dan manifest harus sama dengan
/// artefak training/ekspor. Semua nilai divalidasi saat dimuat.
class PadiModelContract {
  const PadiModelContract({
    required this.labels,
    required this.preprocessing,
    required this.thresholds,
    required this.manifest,
  });

  static const String labelsAsset = 'assets/models/labels.json';
  static const String preprocessingAsset =
      'assets/models/preprocessing_config.json';
  static const String thresholdsAsset = 'assets/models/thresholds.json';
  static const String manifestAsset = 'assets/models/model_manifest.json';

  final LabelsConfig labels;
  final PreprocessingConfig preprocessing;
  final ThresholdsConfig thresholds;
  final ModelManifest manifest;

  static Future<PadiModelContract> loadFromAssets() async {
    final labelsJson = await rootBundle.loadString(labelsAsset);
    final preprocessingJson = await rootBundle.loadString(preprocessingAsset);
    final thresholdsJson = await rootBundle.loadString(thresholdsAsset);
    final manifestJson = await rootBundle.loadString(manifestAsset);
    return PadiModelContract.fromJsonStrings(
      labelsJson: labelsJson,
      preprocessingJson: preprocessingJson,
      thresholdsJson: thresholdsJson,
      manifestJson: manifestJson,
    );
  }

  factory PadiModelContract.fromJsonStrings({
    required String labelsJson,
    required String preprocessingJson,
    required String thresholdsJson,
    required String manifestJson,
  }) {
    return PadiModelContract(
      labels: LabelsConfig.fromJson(_decodeObject(labelsJson, 'labels.json')),
      preprocessing: PreprocessingConfig.fromJson(
        _decodeObject(preprocessingJson, 'preprocessing_config.json'),
      ),
      thresholds: ThresholdsConfig.fromJson(
        _decodeObject(thresholdsJson, 'thresholds.json'),
      ),
      manifest: ModelManifest.fromJson(
        _decodeObject(manifestJson, 'model_manifest.json'),
      ),
    );
  }
}

Map<String, dynamic> _decodeObject(String source, String name) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (error) {
    throw FormatException('$name bukan JSON yang valid: ${error.message}');
  }
  if (decoded is! Map<String, dynamic>) {
    throw FormatException('$name harus berupa objek JSON');
  }
  return decoded;
}
