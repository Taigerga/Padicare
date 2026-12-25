import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/core/model/padi_model_contract.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'kontrak model dari aset memiliki 10 kelas sesuai urutan checkpoint',
    () async {
      final contract = await PadiModelContract.loadFromAssets();

      expect(contract.labels.classes, hasLength(10));
      expect(contract.labels.classes.map((c) => c.id).toList(), [
        'bacterial_leaf_blight',
        'blast',
        'brown_spot',
        'harvest_stage',
        'healthy',
        'hispa_paddy',
        'neck_blast',
        'sheath_blight',
        'tungro',
        'bukan_daun',
      ]);
      expect(contract.labels.classes[9].category, 'bukan_daun');
      expect(contract.labels.negativeClassIndex, 9);
      expect(contract.labels.classes[4].nameId, 'Sehat');
      expect(contract.labels.classes[0].nameId, 'Hawar Daun Bakteri');

      expect(contract.preprocessing.inputHeight, 224);
      expect(contract.preprocessing.inputWidth, 224);
      expect(contract.preprocessing.mean, [0.485, 0.456, 0.406]);
      expect(contract.preprocessing.std, [0.229, 0.224, 0.225]);
      expect(contract.preprocessing.exifTranspose, isTrue);

      expect(contract.thresholds.temperature, 1.7600121995210045);
      expect(contract.thresholds.confidenceThreshold, 0.795);
      expect(contract.thresholds.energyThreshold, -2.7554872035980225);
      expect(contract.thresholds.topK, 3);

      expect(contract.manifest.pteFile, 'resnet50_padi.pte');
      expect(contract.manifest.backend, 'xnnpack');
      expect(contract.manifest.numClasses, 10);
      expect(contract.manifest.pteSha256, matches(RegExp(r'^[0-9a-f]{64}$')));

      final pte = File('assets/models/${contract.manifest.pteFile}');
      expect(pte.existsSync(), isTrue, reason: '.pte harus sudah diekspor');
      expect(pte.lengthSync(), contract.manifest.pteSizeBytes);
    },
  );

  test('kontrak menolak jumlah kelas yang tidak 10', () {
    final labels = File('assets/models/labels.json').readAsStringSync();
    expect(
      () => PadiModelContract.fromJsonStrings(
        labelsJson: labels.replaceFirst('"index": 9', '"index": 10'),
        preprocessingJson: File('assets/models/preprocessing_config.json')
            .readAsStringSync(),
        thresholdsJson: File('assets/models/thresholds.json')
            .readAsStringSync(),
        manifestJson: File('assets/models/model_manifest.json')
            .readAsStringSync(),
      ).labels.classes,
      throwsA(isA<FormatException>()),
    );
  });
}
