import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/core/model/padi_model_contract.dart';
import 'package:kodinganpadi/core/preprocessing/image_preprocessor.dart';

import '../../support/fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ImagePreprocessor preprocessor;

  setUpAll(() async {
    final contract = await PadiModelContract.loadFromAssets();
    preprocessor = ImagePreprocessor.fromConfig(contract.preprocessing);
  });

  test('preprocessing menghasilkan tensor NCHW 1x3x224x224 float32', () {
    final result = preprocessor.process(
      fixtureNamed('synthetic_rgb_640x480').imageBytes(),
    );

    expect(result.tensor.length, 3 * 224 * 224);
    expect(result.bytes.length, 3 * 224 * 224 * 4);
    expect(result.sourceWidth, 640);
    expect(result.sourceHeight, 480);
    final minValue = result.tensor.reduce((a, b) => a < b ? a : b);
    final maxValue = result.tensor.reduce((a, b) => a > b ? a : b);
    expect(minValue, greaterThan(-3.0));
    expect(maxValue, lessThan(3.5));
  });

  test(
    'resize + normalisasi lossless sesuai tensor Python (selisih <= 0.02)',
    () {
      for (final name in [
        'synthetic_rgb_640x480',
        'synthetic_grayscale',
        'synthetic_rgba',
      ]) {
        final fixture = fixtureNamed(name);
        final result = preprocessor.process(fixture.imageBytes());
        final expected = fixture.expectedTensor();

        expect(result.tensor.length, expected.length, reason: name);
        var maxDiff = 0.0;
        var sumDiff = 0.0;
        for (var i = 0; i < expected.length; i++) {
          final diff = (result.tensor[i] - expected[i]).abs();
          if (diff > maxDiff) maxDiff = diff;
          sumDiff += diff;
        }
        final meanDiff = sumDiff / expected.length;
        expect(maxDiff, lessThanOrEqualTo(0.02), reason: '$name max=$maxDiff');
        expect(meanDiff, lessThan(0.001), reason: '$name mean=$meanDiff');
      }
    },
  );

  test('EXIF orientation 6 dan 3 di-transpose seperti Python', () {
    for (final name in ['synthetic_exif_rot6', 'synthetic_exif_rot3']) {
      final fixture = fixtureNamed(name);
      final result = preprocessor.process(fixture.imageBytes());
      final expected = fixture.expectedTensor();

      expect(result.tensor.length, expected.length, reason: name);
      var maxDiff = 0.0;
      var sumDiff = 0.0;
      for (var i = 0; i < expected.length; i++) {
        final diff = (result.tensor[i] - expected[i]).abs();
        if (diff > maxDiff) maxDiff = diff;
        sumDiff += diff;
      }
      final meanDiff = sumDiff / expected.length;
      expect(maxDiff, lessThanOrEqualTo(0.05), reason: '$name max=$maxDiff');
      expect(meanDiff, lessThan(0.015), reason: '$name mean=$meanDiff');
    }
  });

  test('gambar JPEG nyata mendekati tensor Python', () {
    for (final fixture in loadFixtures().where(
      (f) => f.name.startsWith('kelas_'),
    )) {
      final result = preprocessor.process(fixture.imageBytes());
      final expected = fixture.expectedTensor();
      var sumDiff = 0.0;
      var maxDiff = 0.0;
      for (var i = 0; i < expected.length; i++) {
        final diff = (result.tensor[i] - expected[i]).abs();
        sumDiff += diff;
        if (diff > maxDiff) maxDiff = diff;
      }
      final meanDiff = sumDiff / expected.length;
      expect(
        meanDiff,
        lessThan(0.015),
        reason: '${fixture.name} mean=$meanDiff max=$maxDiff',
      );
    }
  });

  test('file rusak ditolak dengan error yang jelas, bukan crash', () {
    final corrupt = fixtureNamed('corrupt');
    expect(
      () => preprocessor.process(corrupt.imageBytes()),
      throwsA(isA<ImagePreprocessException>()),
    );
  });

  test('bytes kosong ditolak dengan error yang jelas', () {
    expect(
      () => preprocessor.process(Uint8List(0)),
      throwsA(isA<ImagePreprocessException>()),
    );
  });
}
