import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../model/padi_model_config.dart';

/// Error saat gambar tidak bisa dibaca/diproses. Pesan aman ditampilkan ke UI.
class ImagePreprocessException implements Exception {
  const ImagePreprocessException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Hasil preprocessing: tensor float32 NCHW siap dikirim ke ExecuTorch.
class ProcessedImage {
  ProcessedImage({
    required this.tensor,
    required this.bytes,
    required this.sourceWidth,
    required this.sourceHeight,
  });

  /// Panjang 1 * 3 * 224 * 224, urutan NCHW.
  final Float32List tensor;

  /// Byte little-endian dari [tensor] (siap untuk TensorData ExecuTorch).
  final Uint8List bytes;

  /// Lebar/tinggi gambar sumber setelah koreksi orientasi EXIF.
  final int sourceWidth;
  final int sourceHeight;
}

/// Menyamai preprocessing training:
/// EXIF transpose -> RGB -> resize langsung ke 224x224 (BILINEAR antialias
/// seperti Pillow) -> skala 0..1 -> normalisasi ImageNet -> NCHW float32.
class ImagePreprocessor {
  ImagePreprocessor({required this.size, required this.mean, required this.std})
    : assert(size > 0),
      assert(mean.length == 3),
      assert(std.length == 3);

  factory ImagePreprocessor.fromConfig(PreprocessingConfig config) {
    return ImagePreprocessor(
      size: config.inputSize,
      mean: config.mean,
      std: config.std,
    );
  }

  final int size;
  final List<double> mean;
  final List<double> std;

  ProcessedImage process(Uint8List encodedBytes) {
    if (encodedBytes.isEmpty) {
      throw const ImagePreprocessException(
        'Gambar tidak bisa dibaca. File gambar kosong atau tidak valid.',
      );
    }

    final img.Image decoded;
    try {
      final result = img.decodeImage(encodedBytes);
      if (result == null) {
        throw const ImagePreprocessException(
          'Gambar tidak bisa dibaca. Pastikan file berupa foto yang valid.',
        );
      }
      decoded = result;
    } on ImagePreprocessException {
      rethrow;
    } catch (_) {
      throw const ImagePreprocessException(
        'Gambar tidak bisa dibaca. Pastikan file berupa foto yang valid.',
      );
    }

    if (decoded.width <= 0 || decoded.height <= 0) {
      throw const ImagePreprocessException(
        'Gambar tidak bisa dibaca. Ukuran gambar tidak valid.',
      );
    }

    final Uint8List rgbBytes;
    final int orientedWidth;
    final int orientedHeight;
    try {
      final oriented = img.bakeOrientation(decoded);
      orientedWidth = oriented.width;
      orientedHeight = oriented.height;
      final rgb = oriented.convert(format: img.Format.uint8, numChannels: 3);
      rgbBytes = rgb.getBytes(order: img.ChannelOrder.rgb);
    } catch (_) {
      throw const ImagePreprocessException(
        'Gambar tidak bisa dibaca. Format gambar tidak didukung.',
      );
    }

    if (rgbBytes.length != orientedWidth * orientedHeight * 3) {
      throw const ImagePreprocessException(
        'Gambar tidak bisa dibaca. Data piksel gambar tidak lengkap.',
      );
    }

    final resized = _resizePillowBilinear(
      rgbBytes,
      orientedWidth,
      orientedHeight,
      size,
    );

    final plane = size * size;
    final tensor = Float32List(plane * 3);
    for (var c = 0; c < 3; c++) {
      final offset = c * plane;
      final meanC = mean[c];
      final invStdC = 1.0 / std[c];
      for (var i = 0; i < plane; i++) {
        final value = resized[i * 3 + c] / 255.0;
        tensor[offset + i] = (value - meanC) * invStdC;
      }
    }

    return ProcessedImage(
      tensor: tensor,
      bytes: tensor.buffer.asUint8List(
        tensor.offsetInBytes,
        tensor.lengthInBytes,
      ),
      sourceWidth: orientedWidth,
      sourceHeight: orientedHeight,
    );
  }
}

class _Tap {
  const _Tap(this.start, this.weights);

  final int start;
  final List<double> weights;
}

List<_Tap> _triangleTaps(int inSize, int outSize) {
  final scale = inSize / outSize;
  final filterScale = math.max(1.0, scale);
  final support = filterScale; // triangle filter support = 1.0 * filterScale
  final taps = <_Tap>[];
  for (var out = 0; out < outSize; out++) {
    final center = (out + 0.5) * scale;
    var xmin = (center - support + 0.5).toInt();
    if (xmin < 0) xmin = 0;
    var xmax = (center + support + 0.5).toInt();
    if (xmax > inSize) xmax = inSize;
    if (xmax < xmin) xmax = xmin;

    final weights = List<double>.filled(xmax - xmin, 0);
    var sum = 0.0;
    for (var x = xmin; x < xmax; x++) {
      var w = 1.0 - ((x - center + 0.5) / filterScale).abs();
      if (w < 0) w = 0;
      weights[x - xmin] = w;
      sum += w;
    }
    if (sum != 0) {
      for (var i = 0; i < weights.length; i++) {
        weights[i] /= sum;
      }
    }
    taps.add(_Tap(xmin, weights));
  }
  return taps;
}

int _roundClipUint8(double value) {
  final rounded = (value + 0.5).floor();
  if (rounded < 0) return 0;
  if (rounded > 255) return 255;
  return rounded;
}

/// Resize BILINEAR ala Pillow `Image.resize((size,size), Image.BILINEAR)`:
/// filter segitiga berskala (antialias), dua pass horizontal lalu vertikal,
/// dengan pembulatan ke uint8 di antara pass.
Uint8List _resizePillowBilinear(
  Uint8List source,
  int srcWidth,
  int srcHeight,
  int targetSize,
) {
  Uint8List horizontal;
  if (srcWidth == targetSize) {
    horizontal = source;
  } else {
    final tapsX = _triangleTaps(srcWidth, targetSize);
    horizontal = Uint8List(srcHeight * targetSize * 3);
    var outIndex = 0;
    for (var y = 0; y < srcHeight; y++) {
      final rowStart = y * srcWidth * 3;
      for (var outX = 0; outX < targetSize; outX++) {
        final tap = tapsX[outX];
        var r = 0.0;
        var g = 0.0;
        var b = 0.0;
        for (var i = 0; i < tap.weights.length; i++) {
          final w = tap.weights[i];
          if (w == 0) continue;
          final idx = rowStart + (tap.start + i) * 3;
          r += source[idx] * w;
          g += source[idx + 1] * w;
          b += source[idx + 2] * w;
        }
        horizontal[outIndex++] = _roundClipUint8(r);
        horizontal[outIndex++] = _roundClipUint8(g);
        horizontal[outIndex++] = _roundClipUint8(b);
      }
    }
  }

  if (srcHeight == targetSize) {
    return horizontal;
  }

  final tapsY = _triangleTaps(srcHeight, targetSize);
  final out = Uint8List(targetSize * targetSize * 3);
  final rowBytes = targetSize * 3;
  var outIndex = 0;
  for (var outY = 0; outY < targetSize; outY++) {
    final tap = tapsY[outY];
    for (var x = 0; x < targetSize; x++) {
      var r = 0.0;
      var g = 0.0;
      var b = 0.0;
      final column = x * 3;
      for (var i = 0; i < tap.weights.length; i++) {
        final w = tap.weights[i];
        if (w == 0) continue;
        final idx = (tap.start + i) * rowBytes + column;
        r += horizontal[idx] * w;
        g += horizontal[idx + 1] * w;
        b += horizontal[idx + 2] * w;
      }
      out[outIndex++] = _roundClipUint8(r);
      out[outIndex++] = _roundClipUint8(g);
      out[outIndex++] = _roundClipUint8(b);
    }
  }
  return out;
}

/// Top-level untuk `compute()` di isolate terpisah.
class PreprocessRequest {
  const PreprocessRequest({
    required this.bytes,
    required this.size,
    required this.mean,
    required this.std,
  });

  final Uint8List bytes;
  final int size;
  final List<double> mean;
  final List<double> std;
}

ProcessedImage preprocessImageInIsolate(PreprocessRequest request) {
  return ImagePreprocessor(
    size: request.size,
    mean: request.mean,
    std: request.std,
  ).process(request.bytes);
}
