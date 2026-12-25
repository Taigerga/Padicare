import 'package:flutter_test/flutter_test.dart';
import 'package:kodinganpadi/features/onboarding/data/onboarding_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('onboarding default belum selesai lalu bisa diselesaikan', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = OnboardingRepository(prefs);

    expect(repo.isCompleted(), isFalse);
    await repo.complete();
    expect(repo.isCompleted(), isTrue);
  });
}
