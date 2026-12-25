import 'package:material_ui/material_ui.dart';

import '../../../app/theme/brand.dart';
import '../domain/auth_state.dart';

String authErrorMessage(Object error) {
  var text = error.toString();
  if (text.startsWith('Exception: ')) {
    text = text.substring('Exception: '.length);
  }
  final lower = text.toLowerCase();
  if (lower.contains('socketexception') ||
      lower.contains('connection refused') ||
      lower.contains('failed host lookup') ||
      lower.contains('clientexception') ||
      lower.contains('xmlhttprequest') ||
      lower.contains('connection closed')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet dan Base URL backend di Pengaturan.';
  }
  if (lower.contains('timeout')) {
    return 'Permintaan ke server melewati batas waktu. Coba lagi.';
  }
  return text;
}

class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class AlreadyLoggedInPanel extends StatelessWidget {
  const AlreadyLoggedInPanel({
    super.key,
    required this.auth,
    required this.onBack,
  });

  final AuthState auth;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: PadiCareLogo(size: 68)),
            const SizedBox(height: 20),
            Center(
              child: IconBadge(
                icon: Icons.verified_user_rounded,
                size: 56,
                radius: 18,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Anda sudah login',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Login sebagai ${auth.displayName}${auth.email != null ? ' (${auth.email})' : ''}.\n'
              'Logout dulu di Pengaturan jika ingin memakai akun lain.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onBack,
              child: const Text('Kembali ke Pengaturan'),
            ),
          ],
        ),
      ),
    );
  }
}
