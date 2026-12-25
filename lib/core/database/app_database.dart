import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class ScanHistoryEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get imagePath => text()();
  TextColumn get source => text()(); // camera/gallery
  IntColumn get top1Index => integer()();
  TextColumn get top1Id => text()();
  TextColumn get top1NameId => text()();
  TextColumn get top1NameEn => text()();
  RealColumn get confidence => real()();
  RealColumn get energy => real()();
  TextColumn get status =>
      text()(); // DITERIMA/TIDAK_YAKIN/OBJEK_ASING/BUKAN_DAUN
  TextColumn get top3Json => text()();
  TextColumn get modelVersion => text()();
  TextColumn get backend => text()();
  RealColumn get inferenceMs => real()();
  RealColumn get preprocessMs => real()();
  RealColumn get totalMs => real()();
  IntColumn get sourceWidth => integer()();
  IntColumn get sourceHeight => integer()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending_sync'))();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [ScanHistoryEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  Future<List<ScanHistoryEntry>> listActive() {
    return (select(scanHistoryEntries)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<void> upsertScan(ScanHistoryEntriesCompanion entry) async {
    await into(scanHistoryEntries).insertOnConflictUpdate(entry);
  }

  Future<void> softDelete(String id, DateTime when) async {
    await (update(scanHistoryEntries)..where((t) => t.id.equals(id))).write(
      ScanHistoryEntriesCompanion(
        deletedAt: Value(when),
        updatedAt: Value(when),
        syncStatus: const Value('pending_sync'),
      ),
    );
  }

  Future<void> clearAll(DateTime when) async {
    await (update(
      scanHistoryEntries,
    )..where((t) => t.deletedAt.isNull())).write(
      ScanHistoryEntriesCompanion(
        deletedAt: Value(when),
        updatedAt: Value(when),
        syncStatus: const Value('pending_sync'),
      ),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'padicare.db'));
    return NativeDatabase.createInBackground(file);
  });
}
