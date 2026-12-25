// Ekspor tensor hasil preprocessing Dart untuk verifikasi parity dengan Python.
//
// Pemakaian:
//   dart run tool/export_dart_tensors.dart --out C:/tmp/padicare_dart_tensors
import 'dart:convert';
import 'dart:io';

import 'package:kodinganpadi/core/model/padi_model_config.dart';
import 'package:kodinganpadi/core/preprocessing/image_preprocessor.dart';

void main(List<String> args) {
  String outDir = 'build/dart_tensors';
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--out' && i + 1 < args.length) {
      outDir = args[i + 1];
    }
  }

  final prep = PreprocessingConfig.fromJson(
    jsonDecode(
      File('assets/models/preprocessing_config.json').readAsStringSync(),
    ) as Map<String, dynamic>,
  );
  final preprocessor = ImagePreprocessor.fromConfig(prep);
  final manifest = jsonDecode(
    File('test/fixtures/manifest.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final out = Directory(outDir)..createSync(recursive: true);

  var count = 0;
  for (final raw in manifest['fixtures'] as List<dynamic>) {
    final item = raw as Map<String, dynamic>;
    if (item['expect_error'] == true) continue;
    final name = item['name'] as String;
    final bytes = File('test/fixtures/${item['image']}').readAsBytesSync();
    final result = preprocessor.process(bytes);
    File('${out.path}/$name.tensor.bin').writeAsBytesSync(result.bytes);
    count++;
  }
  stdout.writeln('OK: $count tensor diekspor ke ${out.path}');
}
