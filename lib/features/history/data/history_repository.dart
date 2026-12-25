import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/inference/padi_scan_service.dart';
import '../../../core/model/padi_model_contract.dart';

typedef ImageStore = Future<String> Function(Uint8List bytes);

class HistoryRepository {
  HistoryRepository({required this.db, Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase db;
  final Uuid _uuid;

  Future<ScanHistoryEntry> saveScan({
    required Uint8List bytes,
    required String source,
    required ScanResult result,
    required PadiModelContract contract,
    required ImageStore storeImage,
  }) async {
    final now = DateTime.now();
    final imagePath = await storeImage(bytes);
    final top = contract.labels.byIndex(result.prediction.top1);
    final entry = ScanHistoryEntriesCompanion.insert(
      id: _uuid.v4(),
      createdAt: now,
      updatedAt: now,
      imagePath: imagePath,
      source: source,
      top1Index: result.prediction.top1,
      top1Id: top.id,
      top1NameId: top.nameId,
      top1NameEn: top.nameEn,
      confidence: result.prediction.confidence,
      energy: result.prediction.energy,
      status: result.prediction.status.apiName,
      top3Json: jsonEncode(
        result.prediction.top3
            .map(
              (e) => {
                'index': e.index,
                'probability': e.probability,
                'id': contract.labels.byIndex(e.index).id,
              },
            )
            .toList(),
      ),
      modelVersion: contract.manifest.version,
      backend: contract.manifest.backend,
      inferenceMs: result.inferenceDuration.inMicroseconds / 1000.0,
      preprocessMs: result.preprocessDuration.inMicroseconds / 1000.0,
      totalMs: result.totalDuration.inMicroseconds / 1000.0,
      sourceWidth: result.sourceWidth,
      sourceHeight: result.sourceHeight,
      syncStatus: const Value('pending_sync'),
    );
    await db.upsertScan(entry);
    final rows = await db.listActive();
    return rows.firstWhere((r) => r.imagePath == imagePath);
  }

  Future<List<ScanHistoryEntry>> list() => db.listActive();

  Future<void> delete(String id) => db.softDelete(id, DateTime.now());

  Future<void> clear() => db.clearAll(DateTime.now());
}
