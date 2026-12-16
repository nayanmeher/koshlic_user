import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/addresses/domain/entities/address_rules.dart';

import 'address_fixtures.dart';

void main() {
  test('phone numbers are accepted however they are typed', () {
    for (final typed in [
      '9876543210',
      '98765 43210',
      '09876543210',
      '+91 98765-43210',
    ]) {
      expect(AddressRules.phone(typed), isNull, reason: typed);
      expect(AddressRules.normalisePhone(typed), '9876543210');
    }
    for (final typed in [null, '', '12345', '1234567890', '98765432101']) {
      expect(AddressRules.phone(typed), isNotNull, reason: '$typed');
    }
  });

  test('a PIN code is six digits and does not start with 0', () {
    expect(AddressRules.postalCode('768001'), isNull);
    for (final typed in [null, '', '76800', '068001', '7680011']) {
      expect(AddressRules.postalCode(typed), isNotNull, reason: '$typed');
    }
  });

  test('printed lines skip what was left out', () {
    expect(testAddress().lines, [
      '12 Weavers Lane',
      'Near Samaleswari Temple',
      'Sambalpur, Odisha 768001',
    ]);
  });
}
