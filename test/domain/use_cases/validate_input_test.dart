import 'package:flutter_test/flutter_test.dart';

import 'package:artistry360_stream/domain/use_cases/validate_input.dart';

void main() {
  test('Ugandan mobile numbers in any common form', () {
    for (final input in ['0772 123 456', '772123456', '+256 772-123-456', '256772123456']) {
      expect(normalizePhone(input), '+256772123456', reason: input);
    }
    expect(normalizePhone('0412 123 456'), isNull, reason: 'landline');
    expect(normalizePhone('07721234'), isNull, reason: 'too short');
  });

  test('email, password, name', () {
    expect(emailProblem('nakato@example.com'), isNull);
    expect(emailProblem('nakato@'), isNotNull);
    expect(passwordProblem('1234567'), isNotNull);
    expect(passwordProblem('12345678'), isNull);
    expect(nameProblem('  '), isNotNull);
    expect(nameProblem('x' * 61), isNotNull);
  });

  test('otp codes and the delete guard', () {
    expect(isOtpCode(' 123456 '), isTrue);
    expect(isOtpCode('12345a'), isFalse);
    expect(confirmsDelete(' delete '), isTrue);
    expect(confirmsDelete('del'), isFalse);
  });
}
