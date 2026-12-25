import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/inference/padi_scan_service.dart';
import '../../../core/inference/prediction_postprocessor.dart';
import '../../../core/model/padi_model_contract.dart';
import '../../../core/preprocessing/image_preprocessor.dart';
import '../../../core/preprocessing/image_quality_checker.dart';
import '../../../app/home_shell.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../../../features/ai/data/ai_service.dart';
import '../../../features/onboarding/presentation/onboarding_page.dart';
import '../../../app/theme/brand.dart';
import '../../../app/theme/padicare_theme.dart';
import 'debug_model_page.dart';
import 'live_scan_page.dart';

enum ScanImageSource { gallery, camera }

typedef ImageBytesPicker = Future<Uint8List?> Function(ScanImageSource source);
typedef ScanHistorySaver = Future<void> Function({
  required Uint8List bytes,
  required String source,
  required ScanResult result,
});

class PadiCareScanApp extends StatefulWidget {
  const PadiCareScanApp({
    super.key,
    required this.service,
    required this.imageBytesPicker,
    this.historySaver,
    this.loadHistory,
    this.deleteHistory,
    this.clearHistory,
    this.initialThemeMode = ThemeMode.system,
    this.showOnboarding = false,
    this.onOnboardingDone,
  });

  final ScanService service;
  final ImageBytesPicker imageBytesPicker;
  final ScanHistorySaver? historySaver;
  final Future<List<ScanHistoryEntry>> Function()? loadHistory;
  final Future<void> Function(String id)? deleteHistory;
  final Future<void> Function()? clearHistory;
  final ThemeMode initialThemeMode;
  final bool showOnboarding;
  final Future<void> Function()? onOnboardingDone;

  @override
  State<PadiCareScanApp> createState() => _PadiCareScanAppState();
}

class _PadiCareScanAppState extends State<PadiCareScanApp> {
  late bool _showOnboarding = widget.showOnboarding;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PadiCare',
      debugShowCheckedModeBanner: false,
      themeMode: widget.initialThemeMode,
      theme: PadiCareTheme.light(),
      darkTheme: PadiCareTheme.dark(),
      home: _showOnboarding
          ? OnboardingPage(
              onDone: () async {
                await widget.onOnboardingDone?.call();
                if (mounted) setState(() => _showOnboarding = false);
              },
            )
          : HomeShell(
              service: widget.service,
              imageBytesPicker: widget.imageBytesPicker,
              historySaver: widget.historySaver,
              loadHistory: widget.loadHistory,
              deleteHistory: widget.deleteHistory,
              clearHistory: widget.clearHistory,
            ),
    );
  }
}

class ScanPage extends StatefulWidget {
  const ScanPage({
    super.key,
    required this.service,
    required this.imageBytesPicker,
    this.historySaver,
    this.apiConfig,
    this.sessionStore,
  });

  final ScanService service;
  final ImageBytesPicker imageBytesPicker;
  final ScanHistorySaver? historySaver;
  final ApiConfigRepository? apiConfig;
  final AuthSessionStore? sessionStore;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _initializing = true;
  String? _loadError;
  bool _analyzing = false;
  String? _error;
  Uint8List? _lastBytes;
  ScanResult? _result;
  ScanImageSource? _lastSource;
  bool _cropBeforeAnalyze = false;
  bool _explaining = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (widget.service.isReady) {
      setState(() {
        _initializing = false;
      });
      return;
    }
    setState(() {
      _initializing = true;
      _loadError = null;
    });
    try {
      await widget.service.initialize();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _loadError = 'Gagal memuat model: ${_describeError(error)}';
      });
      return;
    }
    if (!mounted) return;
    final contract = widget.service.contract;
    debugPrint(
      '[PadiCare] model siap backend=${contract?.manifest.backend} '
      'load_ms=${widget.service.loadDuration?.inMilliseconds}',
    );
    setState(() {
      _initializing = false;
    });
  }

  Future<Uint8List?> _cropImage(Uint8List bytes) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/padicare_crop_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await file.writeAsBytes(bytes, flush: true);
      final cropped = await ImageCropper().cropImage(
        sourcePath: file.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop gambar daun',
            lockAspectRatio: false,
          ),
          IOSUiSettings(title: 'Crop gambar daun'),
        ],
      );
      if (cropped == null) return null;
      return await File(cropped.path).readAsBytes();
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickAndAnalyze(ScanImageSource source) async {
    if (_analyzing || !widget.service.isReady) return;
    final Uint8List? bytes;
    try {
      bytes = await widget.imageBytesPicker(source);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal mengambil gambar: ${_describeError(error)}';
      });
      return;
    }
    if (bytes == null) return;
    if (bytes.isEmpty) {
      if (!mounted) return;
      setState(() {
        _error =
            'Gambar tidak bisa dibaca. File gambar kosong atau tidak valid.';
      });
      return;
    }
    var finalBytes = bytes;
    if (source == ScanImageSource.gallery) {
      if (_cropBeforeAnalyze) {
        final cropped = await _cropImage(finalBytes);
        if (cropped == null) return;
        finalBytes = cropped;
      }
      final report = const ImageQualityChecker().check(finalBytes);
      if (!report.isOk && mounted) {
        final action = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Kualitas gambar perlu dicek'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final issue in report.issues)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('- ${issue.message}'),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Anda bisa crop gambar, lanjutkan analisis, atau pilih ulang.',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'cancel'),
                child: const Text('Pilih ulang'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'crop'),
                child: const Text('Crop'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'continue'),
                child: const Text('Lanjutkan'),
              ),
            ],
          ),
        );
        if (action == 'crop') {
          final cropped = await _cropImage(finalBytes);
          if (cropped == null) return;
          finalBytes = cropped;
        } else if (action != 'continue') {
          return;
        }
      }
    }
    _lastSource = source;
    await _analyze(finalBytes, source: source);
  }

  Future<void> _analyze(
    Uint8List bytes, {
    required ScanImageSource source,
  }) async {
    setState(() {
      _analyzing = true;
      _error = null;
      _result = null;
      _lastBytes = null;
    });
    try {
      final result = await widget.service.analyze(bytes);
      if (!mounted) return;
      final prediction = result.prediction;
      final contract = widget.service.contract;
      final topClass = contract?.labels.byIndex(prediction.top1);
      debugPrint(
        '[PadiCare] scan top1=${topClass?.id}(${prediction.top1}) '
        'conf=${prediction.confidence.toStringAsFixed(6)} '
        'energy=${prediction.energy.toStringAsFixed(6)} '
        'status=${prediction.status.apiName} '
        'infer_ms=${result.inferenceDuration.inMicroseconds / 1000.0} '
        'preprocess_ms=${result.preprocessDuration.inMicroseconds / 1000.0} '
        'total_ms=${result.totalDuration.inMicroseconds / 1000.0} '
        'size=${result.sourceWidth}x${result.sourceHeight}',
      );
      final saver = widget.historySaver;
      if (saver != null) {
        try {
          await saver(bytes: bytes, source: source.name, result: result);
        } catch (e) {
          debugPrint('[PadiCare] simpan riwayat gagal: $e');
        }
      }
      setState(() {
        _analyzing = false;
        _lastBytes = bytes;
        _result = result;
      });
    } catch (error) {
      if (!mounted) return;
      final message = _describeError(error);
      debugPrint('[PadiCare] scan gagal: $message');
      setState(() {
        _analyzing = false;
        _error = message;
      });
    }
  }

  Future<void> _retry() async {
    final bytes = _lastBytes;
    if (bytes == null || _analyzing || !widget.service.isReady) return;
    await _analyze(bytes, source: _lastSource ?? ScanImageSource.gallery);
  }

  void _openChatWithContext() {
    final result = _result;
    final contract = widget.service.contract;
    final extra = <String, dynamic>{
      'initialMessage':
          'Jelaskan hasil scan ini dan tindakan aman yang bisa saya lakukan.',
    };
    if (result != null && contract != null) {
      final top1 = contract.labels.byIndex(result.prediction.top1);
      extra['scanContext'] = {
        'top1Label': top1.nameId,
        'confidence': result.prediction.confidence,
        'status': result.prediction.status.apiName,
        'modelVersion': contract.manifest.version,
        'top3': result.prediction.top3.map((s) {
          final l = contract.labels.byIndex(s.index);
          return {'label': l.nameId, 'confidence': s.probability};
        }).toList(),
      };
    }
    context.push('/chat', extra: extra);
  }

  Future<void> _explainWithAi() async {
    final result = _result;
    final contract = widget.service.contract;
    final apiConfig = widget.apiConfig;
    final session = widget.sessionStore;
    if (result == null || contract == null) return;
    if (apiConfig == null || session == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfigurasi backend belum tersedia.')),
      );
      return;
    }
    setState(() => _explaining = true);
    try {
      final top1 = contract.labels.byIndex(result.prediction.top1);
      final top3 = result.prediction.top3.map((s) {
        final l = contract.labels.byIndex(s.index);
        return <String, dynamic>{
          'label': l.nameId,
          'confidence': s.probability,
        };
      }).toList();
      final ai = AiService(apiConfig: apiConfig, session: session);
      final text = await ai.explainScan(
        top1Label: top1.nameId,
        confidence: result.prediction.confidence,
        status: result.prediction.status.apiName,
        top3: top3,
        modelVersion: contract.manifest.version,
        notes: 'Sumber gambar: ${_lastSource?.name ?? 'unknown'}',
      );
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Penjelasan AI',
                    style: Theme.of(ctx).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Penjelasan ini bersifat edukasi/bantuan awal, bukan diagnosis pasti. Verifikasi ke penyuluh/dinas pertanian bila perlu.',
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(text),
                ],
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mendapat penjelasan AI: $e')),
      );
    } finally {
      if (mounted) setState(() => _explaining = false);
    }
  }

  void _openDebug() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      context.push('/scan/debug');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DebugModelPage(
          service: widget.service,
          imageBytesPicker: widget.imageBytesPicker,
        ),
      ),
    );
  }

  String _describeError(Object error) {
    if (error is ImagePreprocessException) return error.message;
    if (error is ScanException) return error.message;
    if (error is StateError) return error.message;
    return error.toString();
  }

  String _formatDuration(Duration duration) {
    final ms = duration.inMicroseconds / 1000.0;
    if (ms >= 100) return '${ms.round()} ms';
    return '${ms.toStringAsFixed(1)} ms';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ready = !_initializing && widget.service.isReady && !_analyzing;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Daun Padi'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              tooltip: 'Info model (debug)',
              onPressed: widget.service.isReady || _loadError != null
                  ? _openDebug
                  : null,
              icon: const Icon(Icons.info_outline_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ModelStatusCard(
                initializing: _initializing,
                loadError: _loadError,
                ready: widget.service.isReady,
                loadDuration: widget.service.loadDuration,
                formatDuration: _formatDuration,
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(
                        title: 'Pilih sumber gambar',
                        subtitle: 'Kamera, galeri, atau live scan',
                        icon: Icons.photo_camera_rounded,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: ready
                                  ? () =>
                                        _pickAndAnalyze(ScanImageSource.gallery)
                                  : null,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              icon: const Icon(Icons.photo_library_rounded),
                              label: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Pilih dari Galeri'),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: ready
                                  ? () =>
                                        _pickAndAnalyze(ScanImageSource.camera)
                                  : null,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                              icon: const Icon(Icons.photo_camera_rounded),
                              label: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Ambil Foto'),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: ready
                            ? () {
                                final router = GoRouter.maybeOf(context);
                                if (router != null) {
                                  context.push('/scan/live');
                                } else {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => LiveScanPage(
                                        service: widget.service,
                                        historySaver: widget.historySaver,
                                      ),
                                    ),
                                  );
                                }
                              }
                            : null,
                        icon: const Icon(Icons.videocam_rounded),
                        label: const Text('Live Scan Kamera'),
                      ),
                      const SizedBox(height: 4),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Crop sebelum analisis (galeri)'),
                        subtitle: const Text(
                          'Aktifkan jika ingin memotong area daun dulu.',
                        ),
                        value: _cropBeforeAnalyze,
                        onChanged: _analyzing
                            ? null
                            : (v) => setState(() => _cropBeforeAnalyze = v),
                      ),
                    ],
                  ),
                ),
              ),
              if (_analyzing) ...[
                const SizedBox(height: 16),
                const _ProgressCard(label: 'Menganalisis gambar...'),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                _ErrorCard(message: _error!),
              ],
              if (_result != null && _lastBytes != null) ...[
                const SizedBox(height: 14),
                _ResultCard(
                  result: _result!,
                  bytes: _lastBytes!,
                  contract: widget.service.contract!,
                  formatDuration: _formatDuration,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _analyzing ? null : _retry,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Analisis Ulang'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _analyzing
                            ? null
                            : () async {
                                final cropped = await _cropImage(_lastBytes!);
                                if (cropped == null) return;
                                await _analyze(
                                  cropped,
                                  source:
                                      _lastSource ?? ScanImageSource.gallery,
                                );
                              },
                        icon: const Icon(Icons.crop_rounded),
                        label: const Text('Crop & Analisis'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: (_analyzing || _explaining)
                        ? null
                        : _explainWithAi,
                    icon: _explaining
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded),
                    label: Text(
                      _explaining
                          ? 'Meminta penjelasan AI...'
                          : 'Jelaskan dengan AI (online)',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _openChatWithContext,
                    icon: const Icon(Icons.smart_toy_rounded),
                    label: const Text('Tanya AI tentang hasil ini'),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.padi.aiSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_rounded,
                      size: 18,
                      color: context.padi.aiAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Semua proses berjalan offline di perangkat. Foto tidak dikirim ke server.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModelStatusCard extends StatelessWidget {
  const _ModelStatusCard({
    required this.initializing,
    required this.loadError,
    required this.ready,
    required this.loadDuration,
    required this.formatDuration,
  });

  final bool initializing;
  final String? loadError;
  final bool ready;
  final Duration? loadDuration;
  final String Function(Duration) formatDuration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.padi;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(icon: Icons.eco_rounded, size: 42, radius: 14),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deteksi penyakit daun padi',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Model AI berjalan langsung di perangkat',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (initializing)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                    SizedBox(width: 10),
                    Text('Memuat model...'),
                  ],
                ),
              )
            else if (loadError != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        loadError!,
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else if (ready)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: palette.accepted.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: palette.accepted.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Model siap',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (loadDuration != null) ...[
                      const Spacer(),
                      Text(
                        formatDuration(loadDuration!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.bytes,
    required this.contract,
    required this.formatDuration,
  });

  final ScanResult result;
  final Uint8List bytes;
  final PadiModelContract contract;
  final String Function(Duration) formatDuration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.padi;
    final prediction = result.prediction;
    final statusColor = _statusColor(prediction.status, palette);
    final topClass = contract.labels.byIndex(prediction.top1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: ColoredBox(
                  color: theme.colorScheme.surfaceContainerHigh,
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.broken_image_outlined, size: 48),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  children: [
                    Icon(
                      Icons.photo_size_select_large_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Ukuran gambar: ${result.sourceWidth} x ${result.sourceHeight} px',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppPill(
                      label: prediction.status.apiName,
                      color: statusColor,
                      icon: _statusIcon(prediction.status),
                    ),
                    const Spacer(),
                    Text(
                      'Hasil analisis',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _statusDescription(prediction.status),
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                ),
                const Divider(height: 26),
                Text(
                  'Prediksi utama',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  topClass.nameId,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  topClass.nameEn,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.20),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.insights_rounded,
                            size: 18,
                            color: statusColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Keyakinan model: ${(prediction.confidence * 100).toStringAsFixed(1)}%',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: prediction.confidence.clamp(0.0, 1.0),
                          minHeight: 8,
                          color: statusColor,
                          backgroundColor: statusColor.withValues(alpha: 0.16),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Skor keyakinan ini bukan akurasi diagnosis.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 26),
                Text(
                  'Top-3 kelas',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < prediction.top3.length; i++)
                  _TopClassRow(
                    rank: i + 1,
                    info: contract.labels.byIndex(prediction.top3[i].index),
                    probability: prediction.top3[i].probability,
                    highlighted: prediction.top3[i].index == prediction.top1,
                  ),
                const Divider(height: 26),
                Row(
                  children: [
                    Icon(
                      Icons.speed_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Waktu inferensi: ${formatDuration(result.inferenceDuration)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.only(left: 24),
                  child: Text(
                    'Preprocessing: ${formatDuration(result.preprocessDuration)} · Total: ${formatDuration(result.totalDuration)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Color _statusColor(PredictionStatus status, PadiCarePalette palette) {
    return switch (status) {
      PredictionStatus.diterima => palette.accepted,
      PredictionStatus.tidakYakin => palette.unsure,
      PredictionStatus.objekAsing => palette.foreign,
      PredictionStatus.bukanDaun => palette.notLeaf,
    };
  }

  static IconData _statusIcon(PredictionStatus status) {
    return switch (status) {
      PredictionStatus.diterima => Icons.check_circle_rounded,
      PredictionStatus.tidakYakin => Icons.help_rounded,
      PredictionStatus.objekAsing => Icons.report_problem_rounded,
      PredictionStatus.bukanDaun => Icons.block_rounded,
    };
  }

  static String _statusDescription(PredictionStatus status) {
    return switch (status) {
      PredictionStatus.diterima =>
        'Model mengenali gambar sebagai salah satu kelas daun padi.',
      PredictionStatus.tidakYakin =>
        'Model belum cukup yakin. Ambil foto yang lebih jelas dan dekat.',
      PredictionStatus.objekAsing =>
        'Objek tidak menyerupai daun padi yang dikenali model.',
      PredictionStatus.bukanDaun => 'Gambar terdeteksi bukan daun padi.',
    };
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: theme.colorScheme.onErrorContainer,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopClassRow extends StatelessWidget {
  const _TopClassRow({
    required this.rank,
    required this.info,
    required this.probability,
    required this.highlighted,
  });

  final int rank;
  final ClassInfo info;
  final double probability;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (probability * 100).toStringAsFixed(1);
    final fg = highlighted
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: highlighted
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$rank',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: highlighted
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  info.nameId,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: highlighted ? FontWeight.w800 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percent%',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: highlighted
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: probability.clamp(0.0, 1.0),
              minHeight: 6,
              color: highlighted
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
