import 'dart:io';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/brand.dart';
import '../../../app/theme/padicare_theme.dart';
import '../../../core/database/app_database.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({
    super.key,
    required this.loadItems,
    required this.onDelete,
    required this.onClear,
  });

  final Future<List<ScanHistoryEntry>> Function() loadItems;
  final Future<void> Function(String id) onDelete;
  final Future<void> Function() onClear;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<ScanHistoryEntry>> _future;
  String _query = '';
  String _statusFilter = 'SEMUA';

  @override
  void initState() {
    super.initState();
    _future = widget.loadItems();
  }

  void _reload() {
    setState(() {
      _future = widget.loadItems();
    });
  }

  Color _statusColorFor(String status, PadiCarePalette palette) {
    return switch (status) {
      'DITERIMA' => palette.accepted,
      'TIDAK_YAKIN' => palette.unsure,
      'OBJEK_ASING' => palette.foreign,
      'BUKAN_DAUN' => palette.notLeaf,
      _ => palette.notLeaf,
    };
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus semua riwayat?'),
        content: const Text(
          'Riwayat scan lokal akan dihapus dari perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.onClear();
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Scan'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reload,
          ),
          IconButton(
            tooltip: 'Hapus semua',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _confirmClear,
          ),
        ],
      ),
      body: FutureBuilder<List<ScanHistoryEntry>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memuat riwayat: ${snapshot.error}'),
              ),
            );
          }
          final items = snapshot.data ?? const [];
          final filtered = items.where((item) {
            final q = _query.trim().toLowerCase();
            final matchQuery =
                q.isEmpty ||
                item.top1NameId.toLowerCase().contains(q) ||
                item.top1NameEn.toLowerCase().contains(q) ||
                item.status.toLowerCase().contains(q);
            final matchStatus =
                _statusFilter == 'SEMUA' || item.status == _statusFilter;
            return matchQuery && matchStatus;
          }).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Cari nama penyakit/status...',
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final s in const [
                        'SEMUA',
                        'DITERIMA',
                        'TIDAK_YAKIN',
                        'OBJEK_ASING',
                        'BUKAN_DAUN',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(s == 'SEMUA' ? 'Semua' : s),
                            selected: _statusFilter == s,
                            onSelected: (_) =>
                                setState(() => _statusFilter = s),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${filtered.length} dari ${items.length} riwayat',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const _EmptyState(
                        icon: Icons.history_rounded,
                        title: 'Belum ada riwayat scan.',
                        subtitle:
                            'Hasil scan yang kamu simpan akan muncul di sini.',
                      )
                    : filtered.isEmpty
                    ? const _EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Tidak ada hasil yang cocok.',
                        subtitle:
                            'Coba kata kunci lain atau ubah filter status.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final statusColor = _statusColorFor(
                            item.status,
                            context.padi,
                          );
                          return _HistoryCard(
                            item: item,
                            statusColor: statusColor,
                            onDelete: () async {
                              await widget.onDelete(item.id);
                              _reload();
                            },
                            onTap: () {
                              final router = GoRouter.maybeOf(context);
                              if (router != null) {
                                context.push('/history/detail', extra: item);
                              } else {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        HistoryDetailPage(item: item),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.item,
    required this.statusColor,
    required this.onDelete,
    required this.onTap,
  });

  final ScanHistoryEntry item;
  final Color statusColor;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.padi;
    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _Thumb(path: item.imagePath),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.top1NameId,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppPill(
                          label: item.status,
                          color: statusColor,
                          dense: true,
                        ),
                        Text(
                          '${(item.confidence * 100).toStringAsFixed(1)}% • ${item.createdAt.toLocal().toString().substring(0, 16)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Hapus item',
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBadge(icon: icon, size: 64, radius: 20),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.path});
  final String path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = File(path);
    if (!file.existsSync()) {
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.image_not_supported_outlined,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.file(
        file,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        cacheWidth: 192,
        errorBuilder: (context, error, stackTrace) => Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.broken_image_outlined,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class HistoryDetailPage extends StatelessWidget {
  const HistoryDetailPage({super.key, required this.item});
  final ScanHistoryEntry item;

  Color _statusColor(PadiCarePalette palette) {
    return switch (item.status) {
      'DITERIMA' => palette.accepted,
      'TIDAK_YAKIN' => palette.unsure,
      'OBJEK_ASING' => palette.foreign,
      'BUKAN_DAUN' => palette.notLeaf,
      _ => palette.notLeaf,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.padi;
    final file = File(item.imagePath);
    final statusColor = _statusColor(palette);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Riwayat')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          if (file.existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(
                file,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 160,
                  child: Center(
                    child: Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.top1NameId,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.top1NameEn,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AppPill(label: item.status, color: statusColor),
            ],
          ),
          const SizedBox(height: 14),
          _DetailCard(
            title: 'Hasil',
            icon: Icons.fact_check_outlined,
            color: statusColor,
            lines: [
              'Status: ${item.status}',
              'Keyakinan: ${(item.confidence * 100).toStringAsFixed(2)}% (bukan akurasi)',
              'Energy: ${item.energy.toStringAsFixed(4)}',
              'Sumber: ${item.source == 'camera' ? 'Kamera' : 'Galeri'}',
              'Ukuran: ${item.sourceWidth}x${item.sourceHeight}',
            ],
          ),
          const SizedBox(height: 10),
          _DetailCard(
            title: 'Waktu proses',
            icon: Icons.timer_outlined,
            color: palette.aiAccent,
            lines: [
              'Inferensi: ${item.inferenceMs.toStringAsFixed(1)} ms',
              'Preprocessing: ${item.preprocessMs.toStringAsFixed(1)} ms',
              'Total: ${item.totalMs.toStringAsFixed(1)} ms',
            ],
          ),
          const SizedBox(height: 10),
          _DetailCard(
            title: 'Metadata model',
            icon: Icons.memory_rounded,
            color: palette.harvest,
            lines: [
              'Model: ${item.modelVersion}',
              'Backend: ${item.backend}',
              'Sync: ${item.syncStatus}',
              'Waktu scan: ${item.createdAt.toLocal()}',
              'ID: ${item.id}',
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconBadge(
                    icon: Icons.info_rounded,
                    color: palette.aiAccent,
                    background: palette.aiSoft,
                    size: 34,
                    radius: 11,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Catatan: hasil model adalah bantuan awal, bukan diagnosis pasti.',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.lines,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: icon,
                  color: color,
                  background: color.withValues(alpha: 0.12),
                  size: 34,
                  radius: 11,
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  line,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
