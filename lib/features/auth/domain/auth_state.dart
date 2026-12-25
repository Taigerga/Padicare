class AuthState {
  const AuthState({required this.isLoggedIn, this.email, this.name, this.role});

  const AuthState.guest() : this(isLoggedIn: false);

  final bool isLoggedIn;
  final String? email;
  final String? name;
  final String? role;

  String get displayName {
    final n = name?.trim();
    if (n != null && n.isNotEmpty) return n;
    final e = email?.trim();
    if (e != null && e.isNotEmpty) return e.split('@').first;
    return 'Pengguna';
  }

  String get roleLabel {
    switch (role) {
      case 'ADMIN':
        return 'Admin';
      default:
        return 'Pengguna';
    }
  }
}
