import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kodinganpadi/core/preprocessing/image_quality_checker.dart';

void main() {
  test('quality checker returns ok for normal image', () {
    final image = img.Image(width: 320, height: 240);
    img.fill(image, color: img.ColorRgb8(60, 120, 60));
    // add some variation
    for (var y = 0; y < 120; y++) {
      for (var x = 0; x < 160; x++) {
        img.drawPixel(image, x, y, img.ColorRgb8(20, 80, 30));
      }
    }
    final bytes = Uint8List.fromList(img.encodeJpg(image));
    final report = const ImageQualityChecker().check(bytes);
    expect(report.isOk, isTrue);
    expect(report.width, 320);
    expect(report.height, 240);
  });

  test('quality checker flags too small image', () {
    final image = img.Image(width: 40, height: 40);
    img.fill(image, color: img.ColorRgb8(60, 120, 60));
    final bytes = Uint8List.fromList(img.encodePng(image));
    final report = const ImageQualityChecker().check(bytes);
    expect(report.isOk, isFalse);
    expect(
      report.issues.any((i) => i.message.contains('terlalu kecil')),
      isTrue,
    );
  });

  test('quality checker flags dark image', () {
    final image = img.Image(width: 320, height: 240);
    img.fill(image, color: img.ColorRgb8(2, 2, 2));
    final bytes = Uint8List.fromList(img.encodePng(image));
    final report = const ImageQualityChecker().check(bytes);
    expect(report.issues.any((i) => i.message.contains('gelap')), isTrue);
  });
}
