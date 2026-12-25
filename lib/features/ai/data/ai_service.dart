import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.role,
    required this.content,
    this.createdAt,
  });

  final String id;
  final String role;
  final String content;
  final DateTime? createdAt;

  factory AiChatMessage.fromJson(Map<String, dynamic> json) {
    return AiChatMessage(
      id: (json['id'] ?? '').toString(),
      role: (json['role'] ?? 'assistant').toString(),
      content: (json['content'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
    );
  }
}

class AiChatResult {
  const AiChatResult({required this.conversationId, required this.message});
  final String conversationId;
  final AiChatMessage message;
}

class AiService {
  AiService({required this.apiConfig, required this.session});
  final ApiConfigRepository apiConfig;
  final AuthSessionStore session;

  bool get canCall =>
      apiConfig.loadOnlineEnabled() &&
      (session.accessToken?.isNotEmpty ?? false);

  void _ensureReady({bool requireConsent = true}) {
    if (!apiConfig.loadOnlineEnabled()) {
      throw Exception(
        'Mode online nonaktif. Aktifkan di Pengaturan > Backend/API.',
      );
    }
    if (session.accessToken == null || session.accessToken!.isEmpty) {
      throw Exception('Anda belum login. Login dulu di Pengaturan > Akun.');
    }
    if (requireConsent && !apiConfig.loadAiConsent()) {
      throw Exception(
        'Persetujuan AI belum aktif. Aktifkan "Izinkan kirim konteks scan ke AI online" di Pengaturan.',
      );
    }
  }

  Future<String> explainScan({
    required String top1Label,
    required double confidence,
    required String status,
    required List<Map<String, dynamic>> top3,
    String? modelVersion,
    String? notes,
  }) async {
    _ensureReady(requireConsent: true);
    final client = ApiClient(
      baseUrl: apiConfig.loadBaseUrl(),
      session: session,
    );
    double clamp01(num value) => value.clamp(0.0, 1.0).toDouble();
    final safeTop3 = top3
        .map(
          (e) => {
            ...e,
            if (e['confidence'] is num)
              'confidence': clamp01(e['confidence'] as num),
          },
        )
        .toList();
    final res = await client.post('/ai/explain-scan', {
      'top1Label': top1Label,
      'confidence': clamp01(confidence),
      'status': status,
      'top3': safeTop3,
      'modelVersion': modelVersion,
      'notes': notes,
      'consent': true,
    }, auth: true);
    final data = res['data'] as Map<String, dynamic>;
    return (data['content'] as String?) ?? '(Tidak ada penjelasan)';
  }

  Future<AiChatResult> chat({
    required String message,
    String? conversationId,
    Map<String, dynamic>? scanContext,
  }) async {
    _ensureReady(requireConsent: true);
    final client = ApiClient(
      baseUrl: apiConfig.loadBaseUrl(),
      session: session,
    );
    final body = <String, dynamic>{'message': message, 'consent': true};
    final convId = conversationId;
    final ctx = scanContext;
    if (convId != null) body['conversationId'] = convId;
    if (ctx != null) body['scanContext'] = ctx;
    final res = await client.post('/ai/chat', body, auth: true);
    final data = res['data'] as Map<String, dynamic>;
    return AiChatResult(
      conversationId: (data['conversationId'] ?? '').toString(),
      message: AiChatMessage.fromJson(
        (data['message'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
    );
  }

  Future<List<AiChatMessage>> loadMessages(String conversationId) async {
    _ensureReady(requireConsent: false);
    final client = ApiClient(
      baseUrl: apiConfig.loadBaseUrl(),
      session: session,
    );
    final res = await client.get(
      '/ai/conversations/$conversationId/messages',
      auth: true,
    );
    final data = res['data'] as Map<String, dynamic>;
    final items = (data['messages'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => AiChatMessage.fromJson(e.cast<String, dynamic>()))
        .toList();
    return items;
  }
}
