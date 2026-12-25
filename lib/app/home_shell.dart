import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/inference/padi_scan_service.dart';
import '../core/network/api_client.dart';
import '../core/network/api_config.dart';
import '../features/catalog/data/catalog_repository.dart';
import '../features/catalog/domain/disease_info.dart';
import '../features/catalog/presentation/catalog_page.dart';
import '../features/history/presentation/history_page.dart';
import '../features/scan/presentation/scan_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/sync/data/sync_service.dart';
import 'providers.dart';
import 'theme/brand.dart';
import 'theme/padicare_theme.dart';
import 'widgets/padicare_nav_bar.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.service,
    required this.imageBytesPicker,
    this.catalogRepository = const CatalogRepository(),
    this.historySaver,
    this.loadHistory,
    this.deleteHistory,
    this.clearHistory,
    this.initialIndex = 1,
    this.apiConfig,
    this.sessionStore,
    this.syncService,
  });

  final ScanService service;
  final ImageBytesPicker imageBytesPicker;
  final CatalogRepository catalogRepository;
  final ScanHistorySaver? historySaver;
  final Future<List<ScanHistoryEntry>> Function()? loadHistory;
  final Future<void> Function(String id)? deleteHistory;
  final Future<void> Function()? clearHistory;
  final int initialIndex;
  final ApiConfigRepository? apiConfig;
  final AuthSessionStore? sessionStore;
  final SyncService? syncService;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index;
  late final Set<int> _visited;
  final Map<int, Widget> _pages = {};
  final ValueNotifier<int> _homeRefresh = ValueNotifier<int>(0);
  Future<List<DiseaseInfo>>? _catalogFuture;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _visited = {_index};
  }

  @override
  void dispose() {
    _homeRefresh.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != oldWidget.initialIndex) {
      _index = widget.initialIndex;
      _visited.add(_index);
    }
  }

  void _goTo(int index) {
    if (_index == index) {
      if (index == 0) _homeRefresh.value++;
      return;
    }
    setState(() {
      _index = index;
      _visited.add(index);
    });
    if (index == 0) _homeRefresh.value++;
  }

  Widget _buildCatalog() {
    final future = _catalogFuture ??= widget.catalogRepository.loadAll();
    return FutureBuilder<List<DiseaseInfo>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Katalog')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Gagal memuat katalog: ${snapshot.error}'),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return CatalogPage(items: snapshot.data!);
      },
    );
  }

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return _HomeTab(
          service: widget.service,
          loadHistory: widget.loadHistory,
          refresh: _homeRefresh,
          onScan: () => _goTo(1),
          onCatalog: () => _goTo(2),
          onHistory: () => _goTo(3),
        );
      case 1:
        return ScanPage(
          service: widget.service,
          imageBytesPicker: widget.imageBytesPicker,
          historySaver: widget.historySaver,
          apiConfig: widget.apiConfig,
          sessionStore: widget.sessionStore,
        );
      case 2:
        return _buildCatalog();
      case 3:
        return HistoryPage(
          loadItems: widget.loadHistory ?? () async => <ScanHistoryEntry>[],
          onDelete: widget.deleteHistory ?? (_) async {},
          onClear: widget.clearHistory ?? () async {},
        );
      case 4:
        return SettingsPage(
          service: widget.service,
          onClearHistory: widget.clearHistory,
          apiConfig: widget.apiConfig,
          sessionStore: widget.sessionStore,
          syncService: widget.syncService,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = List<Widget>.generate(5, (i) {
      if (!_visited.contains(i)) return const SizedBox.shrink();
      return _pages.putIfAbsent(i, () => _buildPage(i));
    });

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: PadiCareBottomNav(
        selectedIndex: _index,
        onSelected: _goTo,
      ),
    );
  }
}

class _HomeTab extends ConsumerStatefulWidget {
  const _HomeTab({
    required this.service,
    required this.onScan,
    required this.onCatalog,
    required this.onHistory,
    required this.refresh,
    this.loadHistory,
  });
  final ScanService service;
  final VoidCallback onScan;
  final VoidCallback onCatalog;
  final VoidCallback onHistory;
  final Future<List<ScanHistoryEntry>> Function()? loadHistory;
  final ValueNotifier<int> refresh;

  @override
  ConsumerState<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<_HomeTab> {
  List<ConnectivityResult> _connectivity = const [];
  StreamSubscription<List<ConnectivityResult>>? _sub;
  bool _connectivityKnown = false;
  Future<List<ScanHistoryEntry>>? _historyFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    widget.refresh.addListener(_onRefreshRequested);
    _initConnectivity();
  }

  @override
  void didUpdateWidget(covariant _HomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refresh != widget.refresh) {
      oldWidget.refresh.removeListener(_onRefreshRequested);
      widget.refresh.addListener(_onRefreshRequested);
    }
  }

  void _onRefreshRequested() {
    if (!mounted) return;
    setState(_loadHistory);
  }

  void _loadHistory() {
    final loader = widget.loadHistory;
    _historyFuture = loader == null ? null : loader();
  }

  Future<void> _initConnectivity() async {
    try {
      final connectivity = Connectivity();
      final initial = await connectivity.checkConnectivity();
      if (mounted) {
        setState(() {
          _connectivity = initial;
          _connectivityKnown = true;
        });
      }
      _sub = connectivity.onConnectivityChanged.listen((results) {
        if (mounted) {
          setState(() {
            _connectivity = results;
            _connectivityKnown = true;
          });
        }
      });
    } catch (_) {
      if (mounted) setState(() => _connectivityKnown = true);
    }
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_onRefreshRequested);
    _sub?.cancel();
    super.dispose();
  }

  bool get _isOnline {
    return _connectivity.any(
      (r) =>
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.padi;
    final ready = widget.service.isReady;
    final contract = widget.service.contract;
    final online = _isOnline;
    final auth = ref.watch(authStateProvider);
    final connLabel = !_connectivityKnown
        ? 'Mengecek koneksi...'
        : (online ? 'Online' : 'Offline');
    final connSubtitle = !_connectivityKnown
        ? 'Status koneksi perangkat sedang dicek.'
        : (online
              ? 'Ada koneksi internet. Scan tetap diproses offline di perangkat.'
              : 'Tidak ada koneksi internet. Scan tetap bisa dipakai (mode offline).');
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const PadiCareWordmark(
                    subtitle: 'Asisten daun padi offline',
                    logoSize: 42,
                  ),
                  const Spacer(),
                  _ConnectionPill(online: online, known: _connectivityKnown),
                ],
              ),
              const SizedBox(height: 18),
              BrandGradientPanel(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.offline_bolt_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Diproses di perangkat',
                            style: TextStyle(
                              fontFamily: PadiCareTheme.fontFamily,
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Deteksi daun padi offline',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: palette.heroOnColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Scan daun padi dari kamera atau galeri. Hasil diproses di perangkat, tanpa internet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.86),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: widget.onScan,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF14532D),
                          minimumSize: const Size(64, 52),
                        ),
                        icon: const Icon(Icons.center_focus_strong_rounded),
                        label: const Text('Mulai Scan'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionHeader(
                title: 'Akses cepat',
                subtitle: 'Semua fitur utama dalam satu ketukan',
                icon: Icons.bolt_rounded,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.menu_book_rounded,
                      label: 'Lihat Katalog',
                      color: palette.accepted,
                      onTap: widget.onCatalog,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.history_rounded,
                      label: 'Lihat Riwayat',
                      color: palette.harvest,
                      onTap: widget.onHistory,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Chat AI',
                      semanticsLabel: 'Chat Asisten Padi (Online)',
                      color: palette.aiAccent,
                      onTap: () => context.push('/chat'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Status perangkat',
                subtitle: 'Model, koneksi, dan mode akun',
                icon: Icons.monitor_heart_rounded,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      _StatusRow(
                        icon: ready
                            ? Icons.memory_rounded
                            : Icons.hourglass_top_rounded,
                        color: ready ? palette.accepted : palette.unsure,
                        title: ready
                            ? 'Model AI lokal siap'
                            : 'Model AI lokal belum siap',
                        subtitle: ready
                            ? 'Backend: ${contract?.manifest.backend ?? '-'} • Versi: ${contract?.manifest.version ?? '-'} • Muat: ${widget.service.loadDuration?.inMilliseconds ?? '-'} ms'
                            : 'Model sedang dimuat otomatis. Buka tab Scan untuk detail.',
                      ),
                      const Divider(height: 1),
                      _StatusRow(
                        icon: online
                            ? Icons.wifi_rounded
                            : Icons.wifi_off_rounded,
                        color: online ? palette.aiAccent : palette.notLeaf,
                        title: 'Koneksi: $connLabel',
                        subtitle: connSubtitle,
                      ),
                      const Divider(height: 1),
                      _StatusRow(
                        icon: auth.isLoggedIn
                            ? Icons.verified_user_rounded
                            : Icons.person_rounded,
                        color: auth.isLoggedIn
                            ? palette.accepted
                            : palette.notLeaf,
                        title: auth.isLoggedIn ? 'Mode: Login' : 'Mode: Tamu',
                        subtitle: auth.isLoggedIn
                            ? 'Login sebagai ${auth.displayName} (${auth.email ?? '-'}). Data scan tetap diproses offline.'
                            : 'Tanpa login. Data scan disimpan lokal di perangkat ini.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _HistorySummary(future: _historyFuture),
              const SizedBox(height: 16),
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
                        size: 38,
                        radius: 12,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Catatan',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Hasil model adalah bantuan awal, bukan diagnosis pasti. Confidence bukan akurasi.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionPill extends StatelessWidget {
  const _ConnectionPill({required this.online, required this.known});

  final bool online;
  final bool known;

  @override
  Widget build(BuildContext context) {
    final palette = context.padi;
    final theme = Theme.of(context);
    final color = !known
        ? palette.notLeaf
        : (online ? palette.accepted : palette.unsure);
    final label = !known ? 'Mengecek...' : (online ? 'Online' : 'Offline');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.semanticsLabel,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: semanticsLabel ?? label,
      child: PressableScale(
        child: Material(
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: context.padi.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconBadge(
                    icon: icon,
                    color: color,
                    background: color.withValues(alpha: 0.12),
                    size: 42,
                    radius: 14,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            icon: icon,
            color: color,
            background: color.withValues(alpha: 0.12),
            size: 40,
            radius: 13,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistorySummary extends StatelessWidget {
  const _HistorySummary({this.future});
  final Future<List<ScanHistoryEntry>>? future;

  @override
  Widget build(BuildContext context) {
    final historyFuture = future;
    if (historyFuture == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final palette = context.padi;
    return FutureBuilder<List<ScanHistoryEntry>>(
      future: historyFuture,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <ScanHistoryEntry>[];
        final total = items.length;
        final last = items.isEmpty ? null : items.first;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Ringkasan riwayat',
                  subtitle: 'Data scan tersimpan di perangkat',
                  icon: Icons.insights_rounded,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: palette.navActivePill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$total scan',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Total scan tersimpan: $total'),
                const SizedBox(height: 4),
                Text(
                  last == null
                      ? 'Belum ada scan tersimpan.'
                      : 'Terakhir: ${last.top1NameId} (${last.status}, ${(last.confidence * 100).toStringAsFixed(1)}%)',
                ),
                if (last != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'Waktu: ${last.createdAt.toLocal().toString().substring(0, 16)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
