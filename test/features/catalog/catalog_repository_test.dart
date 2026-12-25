import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/features/catalog/data/catalog_repository.dart';

void main() {
  test('katalog memuat 10 entri sesuai id model', () async {
    final repo = CatalogRepository();
    final items = await repo.loadAll();

    expect(items, hasLength(10));
    expect(items.map((e) => e.id), [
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
    expect(items.every((e) => e.nameId.isNotEmpty), isTrue);
    expect(items.every((e) => e.nameEn.isNotEmpty), isTrue);
    expect(items.every((e) => e.description.isNotEmpty), isTrue);
    expect(items.every((e) => e.symptoms.isNotEmpty), isTrue);
    expect(items.every((e) => e.actions.isNotEmpty), isTrue);
  });
}
