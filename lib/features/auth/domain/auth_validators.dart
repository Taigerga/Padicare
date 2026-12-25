final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class AuthValidators {
  const AuthValidators._();

  static String? name(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Nama wajib diisi.';
    if (v.length < 2) return 'Nama minimal 2 karakter.';
    return null;
  }

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Email wajib diisi.';
    if (!_emailPattern.hasMatch(v)) return 'Format email tidak valid.';
    return null;
  }

  static String? loginPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password wajib diisi.';
    return null;
  }

  static String? registerPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password wajib diisi.';
    if (v.length < 8) return 'Password minimal 8 karakter.';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final v = value ?? '';
    if (v.isEmpty) return 'Konfirmasi password wajib diisi.';
    if (v != password) return 'Konfirmasi password tidak sama.';
    return null;
  }
}
