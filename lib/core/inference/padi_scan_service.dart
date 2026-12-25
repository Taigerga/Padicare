import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:executorch_flutter/executorch_flutter.dart';

import '../model/padi_model_contract.dart';
import '../preprocessing/image_preprocessor.dart';
import 'prediction_postprocessor.dart';

/// Error operasional (muat model / inferensi) dengan pesan yang aman untuk UI.
class ScanException implements Exception {
  const ScanException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Hasil satu kali analisis gambar.
class ScanResult {
  const ScanResult({
    required this.prediction,
    required this.sourceWidth,
    required this.sourceHeight,
    required this.preprocessDuration,
    required this.inferenceDuration,
    required this.totalDuration,
  });

  final PredictionResult prediction;
  final int sourceWidth;
  final int sourceHeight;
  final Duration preprocessDuration;
  final Duration inferenceDuration;
  final Duration totalDuration;
}

/// Abstraksi layanan scan agar UI dapat diuji tanpa native ExecuTorch.
abstract class ScanService {
  PadiModelContract? get contract;
  Duration? get loadDuration;
  bool get isReady;

  Future<void> initialize();

  Future<ScanResult> analyze(Uint8List imageBytes);

  Future<void> dispose();
}

/// Implementasi nyata: metadata dari aset, model ExecuTorch nyata,
/// preprocessing Dart di isolate terpisah, postprocessing sesuai kontrak.
class PadiScanService implements ScanService {
  PadiModelContract? _contract;
  ExecuTorchModel? _model;
  Duration? _loadDuration;
  Future<void>? _initializing;
  bool _disposed = false;

  @override
  PadiModelContract? get contract => _contract;

  @override
  Duration? get loadDuration => _loadDuration;

  @override
  bool get isReady => _model != null && _contract != null;

  @override
  Future<void> initialize() {
    if (_disposed) {
      return Future.error(const ScanException('Layanan sudah ditutup.'));
    }
    if (isReady) return Future.value();
    return _initializing ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    try {
      final contract = await PadiModelContract.loadFromAssets();
      final stopwatch = Stopwatch()..start();
      final model = await loadModelFromAsset(contract.manifest.assetPath);
      stopwatch.stop();
      if (_disposed) {
        await model.dispose();
        throw const ScanException('Layanan ditutup saat model dimuat.');
      }
      _contract = contract;
      _model = model;
      _loadDuration = stopwatch.elapsed;
    } catch (error) {
      _initializing = null;
      if (error is ScanException) rethrow;
      throw ScanException('Model tidak dapat dimuat: $error');
    }
  }

  @override
  Future<ScanResult> analyze(Uint8List imageBytes) async {
    final model = _model;
    final contract = _contract;
    if (model == null || contract == null) {
      throw const ScanException(
        'Model belum siap. Muat model terlebih dahulu.',
      );
    }
    if (imageBytes.isEmpty) {
      throw const ImagePreprocessException(
        'Gambar tidak bisa dibaca. File gambar kosong atau tidak valid.',
      );
    }

    final totalStopwatch = Stopwatch()..start();
    final preprocessing = contract.preprocessing;
    final preprocessStopwatch = Stopwatch()..start();
    final ProcessedImage processed;
    try {
      processed = await Isolate.run(
        () => preprocessImageInIsolate(
          PreprocessRequest(
            bytes: imageBytes,
            size: preprocessing.inputSize,
            mean: preprocessing.mean,
            std: preprocessing.std,
          ),
        ),
      );
    } on ImagePreprocessException {
      rethrow;
    } catch (error) {
      throw ImagePreprocessException(
        'Gambar tidak bisa diproses: ${error.toString()}',
      );
    } finally {
      preprocessStopwatch.stop();
    }

    final List<double> logits;
    final inferenceStopwatch = Stopwatch()..start();
    try {
      final outputs = await model.forward([
        TensorData(
          shape: const [1, 3, 224, 224],
          dataType: TensorType.float32,
          data: processed.bytes,
          name: 'input',
        ),
      ]);
      logits = _parseLogits(outputs);
    } catch (error) {
      if (error is ScanException) rethrow;
      throw ScanException('Inferensi gagal: $error');
    } finally {
      inferenceStopwatch.stop();
    }
    totalStopwatch.stop();

    final prediction = PredictionPostprocessor(contract.thresholds)
        .process(logits);
    return ScanResult(
      prediction: prediction,
      sourceWidth: processed.sourceWidth,
      sourceHeight: processed.sourceHeight,
      preprocessDuration: preprocessStopwatch.elapsed,
      inferenceDuration: inferenceStopwatch.elapsed,
      totalDuration: totalStopwatch.elapsed,
    );
  }

  List<double> _parseLogits(List<TensorData> outputs) {
    if (outputs.isEmpty) {
      throw const ScanException('Model tidak mengembalikan output.');
    }
    final output = outputs.first;
    if (output.dataType != TensorType.float32) {
      throw ScanException(
        'Tipe output model tidak didukung: ${output.dataType.displayName}.',
      );
    }
    var elementCount = 1;
    for (final dim in output.shape) {
      elementCount *= dim ?? 0;
    }
    if (elementCount != LabelsConfig.expectedClassCount ||
        output.data.lengthInBytes != LabelsConfig.expectedClassCount * 4) {
      throw ScanException(
        'Bentuk output model tidak sesuai: '
        'shape=${output.shape}, byte=${output.data.lengthInBytes}.',
      );
    }
    final view = ByteData.sublistView(output.data);
    return List<double>.generate(
      LabelsConfig.expectedClassCount,
      (i) => view.getFloat32(i * 4, Endian.little),
      growable: false,
    );
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final model = _model;
    _model = null;
    if (model != null) {
      await model.dispose();
    }
  }
}
