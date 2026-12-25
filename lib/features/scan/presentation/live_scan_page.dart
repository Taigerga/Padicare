import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/brand.dart';
import '../../../app/theme/padicare_theme.dart';
import '../../../core/inference/padi_scan_service.dart';
import '../../../core/inference/prediction_postprocessor.dart';
import '../../../core/model/padi_model_contract.dart';

class LiveScanPage extends StatefulWidget {
  const LiveScanPage({super.key, required this.service, this.historySaver});
  final ScanService service;
  final Future<void> Function({
    required Uint8List bytes,
    required String source,
    required ScanResult result,
  })?
  historySaver;

  @override
  State<LiveScanPage> createState() => _LiveScanPageState();
}

class _LiveScanPageState extends State<LiveScanPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  String? _error;
  bool _initializing = true;
  bool _analyzing = false;
  bool _auto = false;
  Timer? _timer;
  ScanResult? _result;
  Uint8List? _lastBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _timer?.cancel();
      controller.dispose();
      _controller = null;
    } else if (state == AppLifecycleState.resumed) {
      _init();
    }
  }

  Future<void> _init() async {
    setState(() {
      _initializing = true;
      _error = null;
    });
    try {
      if (!widget.service.isReady) {
        await widget.service.initialize();
      }
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _initializing = false;
          _error = 'Kamera tidak ditemukan di perangkat ini.';
        });
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _error = 'Gagal membuka kamera: $e';
      });
    }
  }

  Future<void> _captureAndAnalyze() async {
    final controller = _controller;
    if (_analyzing || controller == null || !controller.value.isInitialized) {
      return;
    }
    if (controller.value.isTakingPicture) return;
    setState(() {
      _analyzing = true;
      _error = null;
    });
    try {
      final file = await controller.takePicture();
      final bytes = await File(file.path).readAsBytes();
      final result = await widget.service.analyze(bytes);
      if (!mounted) return;
      final saver = widget.historySaver;
      if (saver != null) {
        try {
          await saver(bytes: bytes, source: 'camera_live', result: result);
        } catch (_) {}
      }
      setState(() {
        _result = result;
        _lastBytes = bytes;
        _analyzing = false;
      });
      try {
        await File(file.path).delete();
      } catch (_) {}
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _analyzing = false;
        _error = 'Gagal menganalisis frame: $e';
      });
    }
  }

  void _toggleAuto() {
    setState(() {
      _auto = !_auto;
    });
    _timer?.cancel();
    if (_auto) {
      _timer = Timer.periodic(const Duration(seconds: 2), (_) {
        if (!_analyzing && mounted) {
          _captureAndAnalyze();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.padi;
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(title: const Text('Live Scan Kamera')),
      body: _initializing
          ? const Center(child: CircularProgressIndicator())
          : _error != null && controller == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const IconBadge(
                      icon: Icons.videocam_off_rounded,
                      size: 64,
                      radius: 20,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                if (controller != null && controller.value.isInitialized)
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: palette.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: palette.navShadow,
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: controller.value.aspectRatio,
                        child: CameraPreview(controller),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _analyzing
                                    ? null
                                    : _captureAndAnalyze,
                                icon: const Icon(Icons.camera_alt_rounded),
                                label: Text(
                                  _analyzing
                                      ? 'Menganalisis...'
                                      : 'Analisis Frame',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: _toggleAuto,
                              icon: Icon(
                                _auto
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(_auto ? 'Stop Auto' : 'Auto 2 dtk'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Mode live: ambil frame kamera lalu analisis on-device. Mode auto mengambil frame tiap 2 detik (throttled, skip jika inferensi masih berjalan) untuk menjaga performa HP kelas menengah.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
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
                            _error!,
                            style: TextStyle(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_result != null) ...[
                  const SizedBox(height: 14),
                  _LiveResultCard(
                    result: _result!,
                    bytes: _lastBytes,
                    contract: widget.service.contract,
                  ),
                ],
              ],
            ),
    );
  }
}

class _LiveResultCard extends StatelessWidget {
  const _LiveResultCard({
    required this.result,
    required this.bytes,
    required this.contract,
  });
  final ScanResult result;
  final Uint8List? bytes;
  final PadiModelContract? contract;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.padi;
    final prediction = result.prediction;
    final top = contract?.labels.byIndex(prediction.top1);
    final statusColor = switch (prediction.status) {
      PredictionStatus.diterima => palette.accepted,
      PredictionStatus.tidakYakin => palette.unsure,
      PredictionStatus.objekAsing => palette.foreign,
      PredictionStatus.bukanDaun => palette.notLeaf,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: Icons.analytics_rounded,
                  size: 36,
                  radius: 11,
                  color: statusColor,
                ),
                const SizedBox(width: 10),
                Text(
                  'Hasil terbaru',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (bytes != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  bytes!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              top?.nameId ?? '-',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(top?.nameEn ?? '-', style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppPill(
                  label: 'Status: ${prediction.status.apiName}',
                  color: statusColor,
                ),
                AppPill(
                  label:
                      'Keyakinan: ${(prediction.confidence * 100).toStringAsFixed(2)}% (bukan akurasi)',
                  color: palette.aiAccent,
                ),
                AppPill(
                  label: 'Energy: ${prediction.energy.toStringAsFixed(4)}',
                  color: palette.notLeaf,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Waktu: preprocess ${result.preprocessDuration.inMilliseconds} ms · inferensi ${result.inferenceDuration.inMilliseconds} ms · total ${result.totalDuration.inMilliseconds} ms',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
