// Konfigurasi kontrak model (murni Dart, tanpa dependensi Flutter).

int _requireInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is num && value == value.roundToDouble()) return value.toInt();
  throw FormatException('Field "$key" harus bilangan bulat');
}

double _requireDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();
  throw FormatException('Field "$key" harus angka');
}

bool _requireBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  throw FormatException('Field "$key" harus boolean');
}

String _requireString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('Field "$key" harus string tidak kosong');
}

List<double> _requireDoubleList(
  Map<String, dynamic> json,
  String key,
  int length,
) {
  final value = json[key];
  if (value is! List || value.length != length) {
    throw FormatException('Field "$key" harus list $length angka');
  }
  return value
      .map((item) {
        if (item is num) return item.toDouble();
        throw FormatException('Field "$key" harus berisi angka');
      })
      .toList(growable: false);
}

class ClassInfo {
  const ClassInfo({
    required this.index,
    required this.id,
    required this.modelLabel,
    required this.nameEn,
    required this.nameId,
    required this.category,
  });

  final int index;
  final String id;
  final String modelLabel;
  final String nameEn;
  final String nameId;
  final String category;

  factory ClassInfo.fromJson(Map<String, dynamic> json) {
    return ClassInfo(
      index: _requireInt(json, 'index'),
      id: _requireString(json, 'id'),
      modelLabel: _requireString(json, 'model_label'),
      nameEn: _requireString(json, 'name_en'),
      nameId: _requireString(json, 'name_id'),
      category: _requireString(json, 'category'),
    );
  }
}

class LabelsConfig {
  const LabelsConfig({
    required this.version,
    required this.model,
    required this.negativeClassId,
    required this.negativeClassIndex,
    required this.classes,
  });

  static const int expectedClassCount = 10;

  final int version;
  final String model;
  final String negativeClassId;
  final int negativeClassIndex;
  final List<ClassInfo> classes;

  ClassInfo byIndex(int index) {
    if (index < 0 || index >= classes.length) {
      throw RangeError.index(index, classes, 'index');
    }
    return classes[index];
  }

  factory LabelsConfig.fromJson(Map<String, dynamic> json) {
    final rawClasses = json['classes'];
    if (rawClasses is! List) {
      throw const FormatException('Field "classes" harus list');
    }
    final classes = rawClasses
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Setiap kelas harus objek JSON');
          }
          return ClassInfo.fromJson(item);
        })
        .toList(growable: false);

    if (classes.length != expectedClassCount) {
      throw FormatException(
        'labels.json harus berisi $expectedClassCount kelas, '
        'ditemukan ${classes.length}',
      );
    }
    for (var i = 0; i < classes.length; i++) {
      if (classes[i].index != i) {
        throw FormatException(
          'Indeks kelas harus berurutan 0..9; posisi $i berisi '
          'indeks ${classes[i].index}',
        );
      }
    }
    final ids = classes.map((c) => c.id).toSet();
    if (ids.length != classes.length) {
      throw const FormatException('ID kelas harus unik');
    }
    final negativeIndex = _requireInt(json, 'negative_class_index');
    final negativeId = _requireString(json, 'negative_class_id');
    if (negativeIndex != classes.length - 1 ||
        classes[negativeIndex].id != negativeId ||
        negativeId != 'bukan_daun') {
      throw const FormatException(
        'Kelas negatif harus bukan_daun pada indeks terakhir (9)',
      );
    }

    return LabelsConfig(
      version: _requireInt(json, 'version'),
      model: _requireString(json, 'model'),
      negativeClassId: negativeId,
      negativeClassIndex: negativeIndex,
      classes: classes,
    );
  }
}

class PreprocessingConfig {
  const PreprocessingConfig({
    required this.inputHeight,
    required this.inputWidth,
    required this.colorMode,
    required this.exifTranspose,
    required this.mean,
    required this.std,
    required this.layout,
    required this.dtype,
  });

  final int inputHeight;
  final int inputWidth;
  final String colorMode;
  final bool exifTranspose;
  final List<double> mean;
  final List<double> std;
  final String layout;
  final String dtype;

  int get inputSize => inputHeight;

  factory PreprocessingConfig.fromJson(Map<String, dynamic> json) {
    final size = json['input_size'];
    if (size is! List ||
        size.length != 2 ||
        size[0] is! num ||
        size[1] is! num ||
        size[0] != 224 ||
        size[1] != 224) {
      throw const FormatException('input_size harus [224, 224]');
    }
    final colorMode = _requireString(json, 'color_mode');
    if (colorMode != 'RGB') {
      throw FormatException('color_mode harus RGB, ditemukan $colorMode');
    }
    final layout = _requireString(json, 'layout');
    if (layout != 'NCHW') {
      throw FormatException('layout harus NCHW, ditemukan $layout');
    }
    final dtype = _requireString(json, 'dtype');
    if (dtype != 'float32') {
      throw FormatException('dtype harus float32, ditemukan $dtype');
    }
    return PreprocessingConfig(
      inputHeight: (size[0] as num).toInt(),
      inputWidth: (size[1] as num).toInt(),
      colorMode: colorMode,
      exifTranspose: _requireBool(json, 'exif_transpose'),
      mean: _requireDoubleList(json, 'mean', 3),
      std: _requireDoubleList(json, 'std', 3),
      layout: layout,
      dtype: dtype,
    );
  }
}

class ThresholdsConfig {
  const ThresholdsConfig({
    required this.temperature,
    required this.confidenceThreshold,
    required this.energyThreshold,
    required this.negativeClassIndex,
    required this.topK,
  });

  final double temperature;
  final double confidenceThreshold;
  final double energyThreshold;
  final int negativeClassIndex;
  final int topK;

  factory ThresholdsConfig.fromJson(Map<String, dynamic> json) {
    final temperature = _requireDouble(json, 'temperature');
    if (temperature <= 0) {
      throw const FormatException('temperature harus > 0');
    }
    final topK = _requireInt(json, 'top_k');
    if (topK < 1 || topK > LabelsConfig.expectedClassCount) {
      throw const FormatException('top_k di luar rentang 1..10');
    }
    final negativeIndex = _requireInt(json, 'negative_class_index');
    if (negativeIndex != LabelsConfig.expectedClassCount - 1) {
      throw const FormatException('negative_class_index harus 9');
    }
    return ThresholdsConfig(
      temperature: temperature,
      confidenceThreshold: _requireDouble(json, 'confidence_threshold'),
      energyThreshold: _requireDouble(json, 'energy_threshold'),
      negativeClassIndex: negativeIndex,
      topK: topK,
    );
  }
}

class ModelManifest {
  const ModelManifest({
    required this.modelName,
    required this.version,
    required this.pteFile,
    required this.pteSha256,
    required this.pteSizeBytes,
    required this.numClasses,
    required this.inputShape,
    required this.backend,
    required this.executorchVersion,
    required this.torchVersion,
  });

  final String modelName;
  final String version;
  final String pteFile;
  final String pteSha256;
  final int pteSizeBytes;
  final int numClasses;
  final List<int> inputShape;
  final String backend;
  final String executorchVersion;
  final String torchVersion;

  String get assetPath => 'assets/models/$pteFile';

  factory ModelManifest.fromJson(Map<String, dynamic> json) {
    final shapeRaw = json['input_shape'];
    if (shapeRaw is! List || shapeRaw.length != 4) {
      throw const FormatException('input_shape harus 4 dimensi');
    }
    final inputShape = shapeRaw
        .map((item) {
          if (item is num && item == item.roundToDouble()) return item.toInt();
          throw const FormatException(
            'input_shape harus berisi bilangan bulat',
          );
        })
        .toList(growable: false);
    if (inputShape.join(',') != '1,3,224,224') {
      throw FormatException('input_shape tidak didukung: $inputShape');
    }
    final pteSha = _requireString(json, 'pte_sha256');
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(pteSha)) {
      throw const FormatException('pte_sha256 harus hex 64 karakter');
    }
    final numClasses = _requireInt(json, 'num_classes');
    if (numClasses != LabelsConfig.expectedClassCount) {
      throw const FormatException('num_classes manifest harus 10');
    }
    return ModelManifest(
      modelName: _requireString(json, 'model_name'),
      version: _requireString(json, 'version'),
      pteFile: _requireString(json, 'pte_file'),
      pteSha256: pteSha,
      pteSizeBytes: _requireInt(json, 'pte_size_bytes'),
      numClasses: numClasses,
      inputShape: inputShape,
      backend: _requireString(json, 'backend'),
      executorchVersion: _requireString(json, 'executorch_version'),
      torchVersion: _requireString(json, 'torch_version'),
    );
  }
}
