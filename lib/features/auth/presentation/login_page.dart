import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/brand.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../data/backend_auth_service.dart';
import '../domain/auth_state.dart';
import '../domain/auth_validators.dart';
import 'auth_ui.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({
    super.key,
    required this.apiConfig,
    required this.sessionStore,
  });

  final ApiConfigRepository apiConfig;
  final AuthSessionStore sessionStore;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  bool _autovalidate = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _goBackToSettings() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go('/settings');
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _goToRegister() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pushReplacement('/settings/register');
    }
  }

  Future<void> _submit() async {
    if (_loading) return;
    setState(() {
      _autovalidate = true;
      _error = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final baseUrl = widget.apiConfig.loadBaseUrl().trim();
    if (baseUrl.isEmpty) {
      setState(() => _error = 'Base URL backend belum diatur di Pengaturan.');
      return;
    }
    setState(() => _loading = true);
    try {
      final client = ApiClient(baseUrl: baseUrl, session: widget.sessionStore);
      final auth = BackendAuthService(client);
      final data = await auth.login(
        email: _email.text.trim(),
        password: _password.text,
      );
      final user = data['user'] as Map<String, dynamic>?;
      await widget.sessionStore.save(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
        email: user?['email'] as String? ?? _email.text.trim(),
        name: user?['name'] as String?,
        role: user?['role'] as String?,
      );
      if (!mounted) return;
      ref.read(authStateProvider.notifier).state = AuthState(
        isLoggedIn: true,
        email: widget.sessionStore.email,
        name: widget.sessionStore.name,
        role: widget.sessionStore.role,
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Login berhasil.')));
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        router.go('/settings');
      } else {
        Navigator.of(context).maybePop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk Akun')),
      body: SafeArea(
        child: auth.isLoggedIn
            ? AlreadyLoggedInPanel(auth: auth, onBack: _goBackToSettings)
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  const Center(child: PadiCareLogo(size: 60)),
                  const SizedBox(height: 16),
                  Text(
                    'Masuk ke akun PadiCare',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Opsional. Fitur scan offline tetap bisa dipakai tanpa login.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 22),
                  if (_error != null) AuthErrorBanner(message: _error!),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Form(
                            key: _formKey,
                            autovalidateMode: _autovalidate
                                ? AutovalidateMode.onUserInteraction
                                : AutovalidateMode.disabled,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _email,
                                  enabled: !_loading,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    hintText: 'nama@contoh.com',
                                    prefixIcon: Icon(Icons.email_outlined),
                                  ),
                                  validator: AuthValidators.email,
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _password,
                                  enabled: !_loading,
                                  obscureText: _obscure,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: const [AutofillHints.password],
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      tooltip: _obscure
                                          ? 'Tampilkan password'
                                          : 'Sembunyikan password',
                                      onPressed: () =>
                                          setState(() => _obscure = !_obscure),
                                      icon: Icon(
                                        _obscure
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: AuthValidators.loginPassword,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _loading ? null : _submit,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Masuk'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Belum punya akun?'),
                      TextButton(
                        onPressed: _loading ? null : _goToRegister,
                        child: const Text('Daftar di sini'),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
