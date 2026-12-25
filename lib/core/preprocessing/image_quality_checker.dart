import 'dart:typed_data';

import 'package:image/image.dart' as img;

class ImageQualityIssue {
  const ImageQualityIssue(this.message);
  final String message;
}

class ImageQualityReport {
  const ImageQualityReport({
    required this.issues,
    required this.width,
    required this.height,
  });
  final List<ImageQualityIssue> issues;
  final int width;
  final int height;
  bool get isOk => issues.isEmpty;
}

class ImageQualityChecker {
  const ImageQualityChecker();

  ImageQualityReport check(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      // Biarkan alur analisis utama yang menangani error decode agar pesan konsisten.
      return const ImageQualityReport(issues: [], width: 0, height: 0);
    }
    final issues = <ImageQualityIssue>[];
    final w = decoded.width;
    final h = decoded.height;
    if (w < 100 || h < 100) {
      issues.add(
        ImageQualityIssue(
          'Resolusi gambar terlalu kecil ($w x $h). Gunakan foto yang lebih jelas.',
        ),
      );
    }
    // Sample pixels for brightness/variance
    double sum = 0;
    double sumSq = 0;
    int n = 0;
    final stepX = (w / 64).ceil().clamp(1, w);
    final stepY = (h / 64).ceil().clamp(1, h);
    for (int y = 0; y < h; y += stepY) {
      for (int x = 0; x < w; x += stepX) {
        final p = decoded.getPixel(x, y);
        final lum = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
        sum += lum;
        sumSq += lum * lum;
        n++;
      }
    }
    final mean = n == 0 ? 0.0 : sum / n;
    final variance = n == 0 ? 0.0 : (sumSq / n) - (mean * mean);
    if (mean < 25) {
      issues.add(
        const ImageQualityIssue(
          'Foto terlalu gelap. Coba ambil foto dengan pencahayaan lebih terang.',
        ),
      );
    } else if (mean > 245) {
      issues.add(
        const ImageQualityIssue(
          'Foto terlalu terang/overexposed. Coba kurangi cahaya.',
        ),
      );
    }
    if (variance < 80) {
      issues.add(
        const ImageQualityIssue(
          'Foto tampak kurang tajam/kurang kontras. Coba foto lebih dekat dan fokus pada daun.',
        ),
      );
    }
    return ImageQualityReport(issues: issues, width: w, height: h);
  }
}
