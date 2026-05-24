import 'package:flutter_test/flutter_test.dart';
import 'package:mobdev_final_app/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('accepts typical student email', () {
      expect(Validators.email('student@school.edu'), isNull);
    });

    test('trims whitespace before validating', () {
      expect(Validators.email('  a@b.co  '), isNull);
    });

    test('error: empty email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('   '), isNotNull);
      expect(Validators.email(null), isNotNull);
    });

    test('error: invalid email format', () {
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('missing@domain'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('accepts password with 6+ characters', () {
      expect(Validators.password('123456'), isNull);
    });

    test('error: empty password', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password(null), isNotNull);
    });

    test('error: too short', () {
      expect(Validators.password('12345'), isNotNull);
    });
  });
}
