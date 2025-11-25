import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:av3_dev_mobile/domain/usecases/sign_in_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/sign_up_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/sign_out_usecase.dart';
import 'package:av3_dev_mobile/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
class FakeUser extends Fake implements User {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeUser());
  });

  group('Auth UseCases', () {
    late MockAuthRepository repo;

    setUp(() {
      repo = MockAuthRepository();
    });

    test('SignInUseCase calls repository and returns user', () async {
      final usecase = SignInUseCase(repo);
      final fakeUser = FakeUser();
      when(() => repo.signIn('a@b.com', 'pass')).thenAnswer((_) async => fakeUser as User?);

      final res = await usecase.call('a@b.com', 'pass');

      expect(res, isNotNull);
      verify(() => repo.signIn('a@b.com', 'pass')).called(1);
    });

    test('SignUpUseCase calls repository and returns user', () async {
      final usecase = SignUpUseCase(repo);
      final fakeUser = FakeUser();
      when(() => repo.signUp('a@b.com', 'pass')).thenAnswer((_) async => fakeUser as User?);

      final res = await usecase.call('a@b.com', 'pass');

      expect(res, isNotNull);
      verify(() => repo.signUp('a@b.com', 'pass')).called(1);
    });

    test('SignOutUseCase calls repository signOut', () async {
      final usecase = SignOutUseCase(repo);
      when(() => repo.signOut()).thenAnswer((_) async {});

      await usecase.call();

      verify(() => repo.signOut()).called(1);
    });
  });
}
