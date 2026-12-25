import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme/brand.dart';
import '../../../core/inference/padi_scan_service.dart';
import '../../../core/preprocessing/image_preprocessor.dart';
import 'scan_page.dart';

/// Layar diagnostik/debug model. Bukan navigasi utama.
class DebugModelPage extends StatefulWidget {
  const DebugModelPage({
    super.key,
    required this.service,
    required this.imageBytesPicker,
  });

  final ScanService service;
  final ImageBytesPicker imageBytesPicker;

  @override
  State<DebugModelPage> createState() => _DebugModelPageState();
}

class _DebugModelPageState extends State<DebugModelPage> {
  bool _analyzing = false;
  String? _error;
  Uint8List? _lastBytes;
  ScanResult? _result;

  Future<void> _pickAndAnalyze() async {
    if (_analyzing || !widget.service.isReady) return;
    final Uint8List? bytes;
    try {
      bytes = await widget.imageBytesPicker(ScanImageSource.gallery);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memilih gambar: $error');
      return;
    }
    if (bytes == null || bytes.isEmpty) return;
    await _analyze(bytes);
  }

  Future<void> _analyze(Uint8List bytes) async {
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
        '[PadiCare][debug] top1=${topClass?.id}(${prediction.top1}) '
        'conf=${prediction.confidence.toStringAsFixed(6)} '
        'energy=${prediction.energy.toStringAsFixed(6)} '
        'status=${prediction.status.apiName} '
        'infer_ms=${result.inferenceDuration.inMicroseconds / 1000.0} '
        'total_ms=${result.totalDuration.inMicroseconds / 1000.0}',
      );
      setState(() {
        _analyzing = false;
        _lastBytes = bytes;
        _result = result;
      });
    } catch (error) {
      if (!mounted) return;
      final message = switch (error) {
        ImagePreprocessException() => error.message,
        ScanException() => error.message,
        StateError() => error.message,
        _ => error.toString(),
      };
      setState(() {
        _analyzing = false;
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contract = widget.service.contract;
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('Debug Model')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Status model',
                    subtitle: 'Informasi teknis model on-device',
                    icon: Icons.memory_rounded,
                  ),
                  const SizedBox(height: 12),
                  _DebugRow(label: 'Siap: ${widget.service.isReady}'),
                  _DebugRow(
                    label: 'Backend: ${contract?.manifest.backend ?? '-'}',
                  ),
                  _DebugRow(
                    label:
                        'Model: ${contract?.manifest.modelName ?? '-'} v${contract?.manifest.version ?? '-'}',
                  ),
                  _DebugRow(
                    label: 'SHA-256: ${contract?.manifest.pteSha256 ?? '-'}',
                  ),
                  _DebugRow(
                    label:
                        'Load: ${widget.service.loadDuration?.inMilliseconds ?? '-'} ms',
                  ),
                  _DebugRow(
                    label: 'Kelas: ${contract?.labels.classes.length ?? 0}',
                  ),
                  _DebugRow(
                    label:
                        'Threshold conf: ${contract?.thresholds.confidenceThreshold ?? '-'}',
                  ),
                  _DebugRow(
                    label:
                        'Threshold energy: ${contract?.thresholds.energyThreshold ?? '-'}',
                  ),
                  _DebugRow(
                    label:
                        'Temperature: ${contract?.thresholds.temperature ?? '-'}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _analyzing || !widget.service.isReady
                ? null
                : _pickAndAnalyze,
            icon: const Icon(Icons.bug_report_rounded),
            label: const Text('Pilih gambar (debug)'),
          ),
          if (_analyzing)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text('Menganalisis...'),
                  ],
                ),
              ),
            ),
          if (_error != null)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          if (result != null && _lastBytes != null) ...[
            const SizedBox(height: 14),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.memory(
                  _lastBytes!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      title: 'Hasil debug',
                      subtitle: 'Nilai mentah untuk verifikasi model',
                      icon: Icons.science_rounded,
                    ),
                    const SizedBox(height: 12),
                    _DebugRow(
                      label:
                          'Top-1: ${contract?.labels.byIndex(result.prediction.top1).nameId} (${result.prediction.top1})',
                      bold: true,
                    ),
                    _DebugRow(
                      label: 'Status: ${result.prediction.status.apiName}',
                      bold: true,
                    ),
                    _DebugRow(
                      label:
                          'Confidence: ${result.prediction.confidence.toStringAsFixed(6)}',
                    ),
                    _DebugRow(
                      label:
                          'Energy: ${result.prediction.energy.toStringAsFixed(6)}',
                    ),
                    _DebugRow(
                      label:
                          'Preprocess: ${result.preprocessDuration.inMicroseconds / 1000.0} ms',
                    ),
                    _DebugRow(
                      label:
                          'Inference: ${result.inferenceDuration.inMicroseconds / 1000.0} ms',
                    ),
                    _DebugRow(
                      label:
                          'Total: ${result.totalDuration.inMicroseconds / 1000.0} ms',
                    ),
                    _DebugRow(
                      label:
                          'Ukuran: ${result.sourceWidth}x${result.sourceHeight}',
                    ),
                    const Divider(height: 22),
                    Text('Top-3:', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    for (final p in result.prediction.top3)
                      _DebugRow(
                        label:
                            '- ${contract?.labels.byIndex(p.index).id}: ${(p.probability * 100).toStringAsFixed(4)}%',
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DebugRow extends StatelessWidget {
  const _DebugRow({required this.label, this.bold = false});
  final String label;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          height: 1.4,
        ),
      ),
    );
  }
}
