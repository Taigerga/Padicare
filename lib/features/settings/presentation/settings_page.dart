import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/brand.dart';
import '../../../app/theme/padicare_theme.dart';
import '../../../core/inference/padi_scan_service.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../../auth/data/backend_auth_service.dart';
import '../../auth/domain/auth_state.dart';
import '../../sync/data/sync_service.dart';

Future<void> _revokeRefreshToken(
  ApiConfigRepository apiConfig,
  AuthSessionStore session,
  String refreshToken,
) async {
  try {
    final client = ApiClient(
      baseUrl: apiConfig.loadBaseUrl(),
      session: session,
    );
    await BackendAuthService(client).logout(refreshToken: refreshToken);
  } catch (_) {
    // Best effort: logout lokal tetap berjalan walau server tidak terjangkau.
  }
}

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({
    super.key,
    required this.service,
    this.onClearHistory,
    this.apiConfig,
    this.sessionStore,
    this.syncService,
  });

  final ScanService? service;
  final Future<void> Function()? onClearHistory;
  final ApiConfigRepository? apiConfig;
  final AuthSessionStore? sessionStore;
  final SyncService? syncService;

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  late final TextEditingController _baseUrl;
  bool _onlineEnabled = false;
  bool _aiConsent = false;
  bool _syncing = false;
  bool _loggingOut = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _baseUrl = TextEditingController(
      text: widget.apiConfig?.loadBaseUrl() ?? '',
    );
    _onlineEnabled = widget.apiConfig?.loadOnlineEnabled() ?? false;
    _aiConsent = widget.apiConfig?.loadAiConsent() ?? false;
  }

  @override
  void dispose() {
    _baseUrl.dispose();
    super.dispose();
  }

  Future<void> _persistConfig() async {
    final cfg = widget.apiConfig;
    if (cfg == null) return;
    await cfg.saveBaseUrl(_baseUrl.text);
    await cfg.saveOnlineEnabled(_onlineEnabled);
    await cfg.saveAiConsent(_aiConsent);
  }

  Future<void> _saveConfig() async {
    await _persistConfig();
    if (!mounted) return;
    setState(() => _status = 'Konfigurasi backend disimpan.');
  }

  Future<void> _openLogin() async {
    if (widget.apiConfig == null || widget.sessionStore == null) {
      setState(() => _status = 'Konfigurasi backend belum tersedia.');
      return;
    }
    await _persistConfig();
    if (!mounted) return;
    setState(() => _status = '');
    final router = GoRouter.maybeOf(context);
    if (router == null) {
      setState(() => _status = 'Navigasi login tidak tersedia.');
      return;
    }
    router.push('/settings/login');
  }

  Future<void> _openRegister() async {
    if (widget.apiConfig == null || widget.sessionStore == null) {
      setState(() => _status = 'Konfigurasi backend belum tersedia.');
      return;
    }
    await _persistConfig();
    if (!mounted) return;
    setState(() => _status = '');
    final router = GoRouter.maybeOf(context);
    if (router == null) {
      setState(() => _status = 'Navigasi register tidak tersedia.');
      return;
    }
    router.push('/settings/register');
  }

  Future<void> _sync() async {
    if (_syncing) return;
    await _persistConfig();
    final sync = widget.syncService;
    if (sync == null) return;
    setState(() {
      _syncing = true;
      _status = 'Menyinkronkan riwayat...';
    });
    try {
      final count = await sync.syncPending();
      if (!mounted) return;
      setState(() => _status = 'Sync berhasil: $count item.');
    } catch (e) {
      if (!mounted) return;
      var msg = e.toString();
      if (msg.startsWith('Exception: ')) {
        msg = msg.substring('Exception: '.length);
      }
      setState(() => _status = 'Sync gagal: $msg');
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    final session = widget.sessionStore;
    if (session == null) return;
    setState(() => _loggingOut = true);
    final refreshToken = session.refreshToken;
    final online = _onlineEnabled;
    final apiConfig = widget.apiConfig;
    await session.clear();
    if (!mounted) return;
    ref.read(authStateProvider.notifier).state = const AuthState.guest();
    setState(() {
      _loggingOut = false;
      _status = 'Logout berhasil. Sekarang mode tamu.';
    });
    if (online && apiConfig != null && refreshToken != null) {
      unawaited(_revokeRefreshToken(apiConfig, session, refreshToken));
    }
  }

  Future<void> _chooseTheme(ThemeMode mode) async {
    ref.read(themeModeProvider.notifier).state = mode;
    await ref.read(settingsRepositoryProvider).saveThemeMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.padi;
    final contract = widget.service?.contract;
    final auth = ref.watch(authStateProvider);
    final mode = ref.watch(themeModeProvider);
    final loggedIn = auth.isLoggedIn;
    final initial = auth.displayName.isEmpty
        ? '?'
        : auth.displayName.characters.first.toUpperCase();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PadiCareWordmark(
              subtitle: 'Preferensi & data aplikasi',
              logoSize: 40,
            ),
            const SizedBox(height: 20),
            const SectionHeader(
              title: 'Tampilan',
              subtitle: 'Pilih tema yang nyaman untuk mata',
              icon: Icons.palette_rounded,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Sistem'),
                      icon: Icon(Icons.phone_android),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Terang'),
                      icon: Icon(Icons.light_mode),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Gelap'),
                      icon: Icon(Icons.dark_mode),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (v) => _chooseTheme(v.first),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Backend (opsional, online)',
              subtitle: 'Scan, riwayat, dan katalog tetap jalan offline',
              icon: Icons.cloud_outlined,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 16),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                      ),
                      title: const Text('Aktifkan fitur online'),
                      subtitle: const Text(
                        'Default OFF. Scan, riwayat, dan katalog tetap jalan offline.',
                      ),
                      value: _onlineEnabled,
                      onChanged: (v) async {
                        setState(() => _onlineEnabled = v);
                        await widget.apiConfig?.saveOnlineEnabled(v);
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                      ),
                      title: const Text(
                        'Izinkan kirim konteks scan ke AI online',
                      ),
                      subtitle: const Text(
                        'Default OFF. Saat aktif, ringkasan hasil scan (label/confidence/status/top-3) boleh dikirim ke backend AI untuk penjelasan/chat. Foto tidak dikirim otomatis.',
                      ),
                      value: _aiConsent,
                      onChanged: (v) async {
                        setState(() => _aiConsent = v);
                        await widget.apiConfig?.saveAiConsent(v);
                      },
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 14, 10, 0),
                      child: Column(
                        children: [
                          TextField(
                            controller: _baseUrl,
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              labelText: 'Base URL API',
                              hintText: 'http://10.0.2.2:3000/api/v1',
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.tonalIcon(
                              onPressed: _saveConfig,
                              icon: const Icon(Icons.save_outlined),
                              label: const Text('Simpan konfigurasi backend'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Akun (opsional)',
              subtitle: 'Untuk sinkronisasi riwayat & fitur AI online',
              icon: Icons.badge_outlined,
            ),
            const SizedBox(height: 10),
            if (!loggedIn)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(
                            icon: Icons.person_outline_rounded,
                            color: palette.notLeaf,
                            size: 40,
                            radius: 13,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Mode tamu — belum login',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Login diperlukan untuk sync riwayat dan AI online. Tanpa login semua fitur scan tetap bisa dipakai.',
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _openLogin,
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('Login'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _openRegister,
                              icon: const Icon(Icons.person_add_alt_1_outlined),
                              label: const Text('Register'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: palette.brandGradient,
                              ),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initial,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  auth.displayName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${auth.email ?? '-'}\nStatus: sudah login (${auth.roleLabel})',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Token tersimpan lokal. Data tetap diproses offline di perangkat.',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: _loggingOut ? null : _logout,
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text('Logout'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: (_onlineEnabled && loggedIn && !_syncing)
                    ? _sync
                    : null,
                icon: _syncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded),
                label: Text(_syncing ? 'Menyinkronkan...' : 'Sync sekarang'),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              !loggedIn
                  ? 'Status login: belum login (mode tamu). Login dulu untuk sync.'
                  : _onlineEnabled
                  ? 'Status login: sudah login (${auth.email ?? '-'}).'
                  : 'Status login: sudah login. Aktifkan fitur online untuk sync.',
              style: theme.textTheme.bodySmall,
            ),
            if (_status.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _status,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Model & pemrosesan',
              subtitle: 'Informasi model AI di perangkat',
              icon: Icons.memory_rounded,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      icon: Icons.check_circle_outline_rounded,
                      label:
                          'Status model: ${widget.service?.isReady == true ? "Siap" : "Belum siap"}',
                    ),
                    _InfoRow(
                      icon: Icons.layers_outlined,
                      label: 'Backend: ${contract?.manifest.backend ?? '-'}',
                    ),
                    _InfoRow(
                      icon: Icons.tag_rounded,
                      label:
                          'Versi model: ${contract?.manifest.version ?? '-'}',
                    ),
                    _InfoRow(
                      icon: Icons.insert_drive_file_outlined,
                      label: 'File model: ${contract?.manifest.pteFile ?? '-'}',
                    ),
                    _InfoRow(
                      icon: Icons.speed_rounded,
                      label:
                          'ExecuTorch: ${contract?.manifest.executorchVersion ?? '-'}',
                    ),
                    _InfoRow(
                      icon: Icons.timer_outlined,
                      label:
                          'Waktu muat: ${widget.service?.loadDuration?.inMilliseconds ?? '-'} ms',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Penyimpanan',
              subtitle: 'Riwayat scan tersimpan di perangkat',
              icon: Icons.folder_outlined,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.storage_rounded),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Riwayat scan lokal',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Tersimpan lokal (SQLite/Drift). Sync ke server hanya saat fitur online aktif dan Anda login.',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (widget.onClearHistory != null) ...[
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Hapus semua riwayat'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                          side: BorderSide(
                            color: theme.colorScheme.error.withValues(
                              alpha: 0.4,
                            ),
                          ),
                        ),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Hapus semua riwayat?'),
                              content: const Text(
                                'Semua riwayat scan lokal akan dihapus.',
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
                            await widget.onClearHistory!();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Riwayat dihapus.'),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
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
                            'PadiCare',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Offline-first. Fitur online/sync/AI opsional. Hasil model bukan diagnosis pasti.',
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
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
