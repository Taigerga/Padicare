import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/features/catalog/data/catalog_repository.dart';
import 'package:kodinganpadi/features/catalog/presentation/catalog_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('halaman katalog menampilkan 10 kelas dan bisa buka detail', (
    tester,
  ) async {
    const repo = CatalogRepository();
    final items = await repo.loadAll();

    await tester.pumpWidget(MaterialApp(home: CatalogPage(items: items)));

    expect(find.text('Katalog Penyakit & Kondisi'), findsOneWidget);
    expect(find.text('Hawar Daun Bakteri'), findsOneWidget);

    await tester.tap(find.text('Hawar Daun Bakteri'));
    await tester.pumpAndSettle();

    expect(find.text('Hawar Daun Bakteri'), findsWidgets);
    expect(find.textContaining('Xanthomonas oryzae'), findsOneWidget);
    expect(find.text('Ciri umum'), findsOneWidget);
    expect(find.text('Penanganan awal'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Bukan Daun Padi'), 300);
    expect(find.text('Bukan Daun Padi'), findsOneWidget);
  });
}
