import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class FixtureEntry {
  FixtureEntry({
    required this.name,
    required this.kind,
    required this.imagePath,
    this.expectError = false,
    this.expectedJsonPath,
    this.expectedTensorPath,
  });

  final String name;
  final String kind;
  final String imagePath;
  final bool expectError;
  final String? expectedJsonPath;
  final String? expectedTensorPath;

  bool get hasExpectedTensor => expectedTensorPath != null;

  Uint8List imageBytes() => File(imagePath).readAsBytesSync();

  Map<String, dynamic> expectedJson() =>
      jsonDecode(File(expectedJsonPath!).readAsStringSync())
          as Map<String, dynamic>;

  Float32List expectedTensor() {
    final bytes = File(expectedTensorPath!).readAsBytesSync();
    final data = ByteData.sublistView(bytes);
    final length = bytes.lengthInBytes ~/ 4;
    final result = Float32List(length);
    for (var i = 0; i < length; i++) {
      result[i] = data.getFloat32(i * 4, Endian.little);
    }
    return result;
  }
}

List<FixtureEntry> loadFixtures() {
  final manifest = jsonDecode(
    File('test/fixtures/manifest.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final fixtures = manifest['fixtures'] as List<dynamic>;
  return fixtures.map((raw) {
    final item = raw as Map<String, dynamic>;
    final name = item['name'] as String;
    return FixtureEntry(
      name: name,
      kind: item['kind'] as String,
      imagePath: 'test/fixtures/${item['image']}',
      expectError: item['expect_error'] == true,
      expectedJsonPath: item['expect_error'] == true
          ? null
          : 'test/fixtures/expected/$name.json',
      expectedTensorPath: item['expect_error'] == true
          ? null
          : 'test/fixtures/expected/$name.tensor.bin',
    );
  }).toList();
}

FixtureEntry fixtureNamed(String name) =>
    loadFixtures().firstWhere((fixture) => fixture.name == name);
