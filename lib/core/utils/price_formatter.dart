/// Formats prices held as whole paise (1 rupee = 100 paise) for display.
///
/// Prices are stored as integers so totals never pick up floating-point
/// rounding errors. Rupees use Indian digit grouping: `₹1,25,000`.
abstract final class PriceFormatter {
  static const String rupeeSymbol = '₹';

  /// `4250000` -> `₹42,500`; `4250050` -> `₹42,500.50`.
  static String format(int paise) {
    final negative = paise < 0;
    final absolute = paise.abs();
    final rupees = absolute ~/ 100;
    final remainder = absolute % 100;
    final grouped = _groupIndian(rupees.toString());
    final decimals = remainder == 0
        ? ''
        : '.${remainder.toString().padLeft(2, '0')}';
    return '${negative ? '-' : ''}$rupeeSymbol$grouped$decimals';
  }

  /// Groups the last three digits, then every two: `125000` -> `1,25,000`.
  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    return '${groups.join(',')},$lastThree';
  }
}
