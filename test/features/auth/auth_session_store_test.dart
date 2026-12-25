import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/core/network/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _fakeJwt(Map<String, dynamic> payload) {
  final header = base64Url
      .encode(utf8.encode('{"alg":"none"}'))
      .replaceAll('=', '');
  final body = base64Url
      .encode(utf8.encode(jsonEncode(payload)))
      .replaceAll('=', '');
  return '$header.$body.signature';
}

void main() {
  test('AuthSessionStore menyimpan dan menghapus sesi', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = AuthSessionStore(prefs);

    expect(store.isLoggedIn, isFalse);
    expect(store.email, isNull);

    final token = _fakeJwt({'email': 'budi@contoh.com', 'role': 'USER'});
    await store.save(
      accessToken: token,
      refreshToken: 'refresh-token',
      email: 'budi@contoh.com',
      name: 'Budi',
      role: 'USER',
    );

    expect(store.isLoggedIn, isTrue);
    expect(store.email, 'budi@contoh.com');
    expect(store.name, 'Budi');
    expect(store.role, 'USER');

    await store.clear();
    expect(store.isLoggedIn, isFalse);
    expect(store.email, isNull);
    expect(store.name, isNull);
    expect(store.role, isNull);
  });

  test(
    'AuthSessionStore membaca email dan role dari JWT bila belum tersimpan',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = AuthSessionStore(prefs);

      await store.save(
        accessToken: _fakeJwt({
          'email': 'dari-token@contoh.com',
          'role': 'ADMIN',
        }),
        refreshToken: 'refresh-token',
      );

      expect(store.isLoggedIn, isTrue);
      expect(store.email, 'dari-token@contoh.com');
      expect(store.role, 'ADMIN');
      expect(store.name, isNull);
    },
  );
}
