import 'package:auth/auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginIdentifier', () {
    test('username accepts any non-empty text', () {
      expect(LoginIdentifier.username.isValid('demo'), isTrue);
      expect(LoginIdentifier.username.isValid('  '), isFalse);
    });

    test('email needs a well-formed address', () {
      expect(LoginIdentifier.email.isValid('ops@example.test'), isTrue);
      expect(LoginIdentifier.email.isValid('ops@example'), isFalse);
      expect(LoginIdentifier.email.isValid('not an email'), isFalse);
      expect(LoginIdentifier.email.isValid(''), isFalse);
    });

    test('request keys match the API field names', () {
      expect(LoginIdentifier.username.requestKey, 'username');
      expect(LoginIdentifier.email.requestKey, 'email');
    });
  });

  group('LoginState', () {
    test('form validity follows the identifier type', () {
      const user = LoginState(identifier: 'abc', password: 'x');
      const email = LoginState(
        identifierType: LoginIdentifier.email,
        identifier: 'abc',
        password: 'x',
      );
      expect(user.isFormValid, isTrue);
      expect(email.isFormValid, isFalse);
      expect(email.copyWith(identifier: 'a@b.co').isFormValid, isTrue);
    });
  });
}
