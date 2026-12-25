import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/features/auth/domain/auth_state.dart';
import 'package:kodinganpadi/features/auth/domain/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('name wajib dan minimal 2 karakter', () {
      expect(AuthValidators.name(''), 'Nama wajib diisi.');
      expect(AuthValidators.name('A'), 'Nama minimal 2 karakter.');
      expect(AuthValidators.name('Budi'), isNull);
    });

    test('email wajib dan format valid', () {
      expect(AuthValidators.email(''), 'Email wajib diisi.');
      expect(AuthValidators.email('bukan-email'), 'Format email tidak valid.');
      expect(AuthValidators.email('budi@contoh.com'), isNull);
    });

    test('password login wajib diisi', () {
      expect(AuthValidators.loginPassword(''), 'Password wajib diisi.');
      expect(AuthValidators.loginPassword('x'), isNull);
    });

    test('password register minimal 8 karakter', () {
      expect(AuthValidators.registerPassword(''), 'Password wajib diisi.');
      expect(
        AuthValidators.registerPassword('1234567'),
        'Password minimal 8 karakter.',
      );
      expect(AuthValidators.registerPassword('12345678'), isNull);
    });

    test('konfirmasi password harus sama', () {
      expect(
        AuthValidators.confirmPassword('', '12345678'),
        'Konfirmasi password wajib diisi.',
      );
      expect(
        AuthValidators.confirmPassword('12345679', '12345678'),
        'Konfirmasi password tidak sama.',
      );
      expect(AuthValidators.confirmPassword('12345678', '12345678'), isNull);
    });
  });

  group('AuthState', () {
    test('displayName memakai nama lalu fallback email', () {
      expect(
        const AuthState(
          isLoggedIn: true,
          name: 'Budi',
          email: 'b@x.id',
        ).displayName,
        'Budi',
      );
      expect(
        const AuthState(isLoggedIn: true, email: 'budi@contoh.com').displayName,
        'budi',
      );
      expect(const AuthState.guest().displayName, 'Pengguna');
    });

    test('mode tamu tidak login', () {
      const guest = AuthState.guest();
      expect(guest.isLoggedIn, isFalse);
      expect(guest.roleLabel, 'Pengguna');
    });
  });
}
