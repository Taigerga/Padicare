import 'dart:io';

import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';

class SyncService {
  SyncService({
    required this.apiConfig,
    required this.session,
    required this.loadHistory,
  });
  final ApiConfigRepository apiConfig;
  final AuthSessionStore session;
  final Future<List<ScanHistoryEntry>> Function() loadHistory;

  Future<int> syncPending() async {
    final client = ApiClient(
      baseUrl: apiConfig.loadBaseUrl(),
      session: session,
    );
    final items = await loadHistory();
    if (items.isEmpty) return 0;
    final payload = <Map<String, dynamic>>[];
    for (final e in items) {
      String? imagePath = e.imagePath;
      final file = File(e.imagePath);
      if (file.existsSync()) {
        try {
          final uploaded = await client.uploadFile(
            '/storage/scans/image',
            file: file,
            auth: true,
          );
          final data = uploaded['data'] as Map<String, dynamic>?;
          imagePath = (data?['path'] as String?) ?? imagePath;
        } catch (_) {
          // best effort: tetap sync metadata walau upload gagal
        }
      }
      payload.add({
        'clientScanId': e.id,
        'imagePath': imagePath,
        'source': e.source,
        'top1Index': e.top1Index,
        'top1Id': e.top1Id,
        'top1NameId': e.top1NameId,
        'top1NameEn': e.top1NameEn,
        'confidence': e.confidence,
        'energy': e.energy,
        'status': e.status,
        'top3Json': e.top3Json,
        'modelVersion': e.modelVersion,
        'backend': e.backend,
        'inferenceMs': e.inferenceMs,
        'preprocessMs': e.preprocessMs,
        'totalMs': e.totalMs,
        'sourceWidth': e.sourceWidth,
        'sourceHeight': e.sourceHeight,
        'scannedAt': e.createdAt.toIso8601String(),
        'consentUpload': false,
      });
    }
    final res = await client.post('/sync/scans', {
      'items': payload,
    }, auth: true);
    final data = res['data'] as Map<String, dynamic>;
    return (data['synced'] as num).toInt();
  }
}
