import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:av3_dev_mobile/presentation/providers/auth_provider.dart';
import 'package:av3_dev_mobile/domain/usecases/sign_in_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/sign_up_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/sign_out_usecase.dart';

class MockSignIn extends Mock implements SignInUseCase {}
class MockSignUp extends Mock implements SignUpUseCase {}
class MockSignOut extends Mock implements SignOutUseCase {}

void main() {
  group('AuthProvider', () {
    late MockSignIn signIn;
    late MockSignUp signUp;
    late MockSignOut signOut;
    late AuthProvider provider;

    setUp(() {
      signIn = MockSignIn();
      signUp = MockSignUp();
      signOut = MockSignOut();
      provider = AuthProvider(signInUseCase: signIn, signUpUseCase: signUp, signOutUseCase: signOut);
    });

    test('signIn toggles loading and calls usecase', () async {
      when(() => signIn.call('a@b.com', 'pass')).thenAnswer((_) async => null);

      final future = provider.signIn('a@b.com', 'pass');
      expect(provider.isLoading, isTrue);
      await future;
      expect(provider.isLoading, isFalse);
      verify(() => signIn.call('a@b.com', 'pass')).called(1);
    });

    test('signUp toggles loading and calls usecase', () async {
      when(() => signUp.call('a@b.com', 'pass')).thenAnswer((_) async => null);

      final future = provider.signUp('a@b.com', 'pass');
      expect(provider.isLoading, isTrue);
      await future;
      expect(provider.isLoading, isFalse);
      verify(() => signUp.call('a@b.com', 'pass')).called(1);
    });

    test('signOut calls usecase', () async {
      when(() => signOut.call()).thenAnswer((_) async {});

      await provider.signOut();

      verify(() => signOut.call()).called(1);
    });
  });
}
