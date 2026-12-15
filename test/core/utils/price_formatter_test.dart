import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/utils/price_formatter.dart';
import 'package:koshilc_user/core/widgets/price_tag.dart';

void main() {
  group('PriceFormatter.format', () {
    test('formats whole rupees without decimals', () {
      expect(PriceFormatter.format(0), '₹0');
      expect(PriceFormatter.format(85000), '₹850');
      expect(PriceFormatter.format(425000), '₹4,250');
    });

    test('uses Indian digit grouping', () {
      expect(PriceFormatter.format(12500000), '₹1,25,000');
      expect(PriceFormatter.format(1234567800), '₹1,23,45,678');
    });

    test('shows paise when there are any', () {
      expect(PriceFormatter.format(425050), '₹4,250.50');
      expect(PriceFormatter.format(105), '₹1.05');
    });

    test('keeps the sign of negative amounts', () {
      expect(PriceFormatter.format(-7900), '-₹79');
    });
  });

  group('PriceTag.discountPercent', () {
    test('rounds down so the discount is never overstated', () {
      expect(PriceTag.discountPercent(425000, 490000), 13);
      expect(PriceTag.discountPercent(100, 100), 0);
      expect(PriceTag.discountPercent(100, 0), 0);
    });
  });
}
