/// What a deliverable Indian address needs. The checks return the problem to
/// show the customer, or null when the value is fine.
abstract final class AddressRules {
  static String? required(String? value, String problem) =>
      (value ?? '').trim().isEmpty ? problem : null;

  static String? phone(String? value) =>
      RegExp(r'^[6-9][0-9]{9}$').hasMatch(normalisePhone(value ?? ''))
      ? null
      : 'Enter a 10-digit mobile number';

  static String? postalCode(String? value) =>
      RegExp(r'^[1-9][0-9]{5}$').hasMatch((value ?? '').trim())
      ? null
      : 'Enter a 6-digit PIN code';

  /// The ten digits of a mobile number typed with spaces, 0 or +91.
  static String normalisePhone(String value) {
    final digits = value.replaceAll(RegExp('[^0-9]'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      return digits.substring(2);
    }
    if (digits.length == 11 && digits.startsWith('0')) {
      return digits.substring(1);
    }
    return digits;
  }

  /// States and union territories, in alphabetical order.
  static const List<String> states = [
    'Andaman and Nicobar Islands',
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chandigarh',
    'Chhattisgarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Delhi',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jammu and Kashmir',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Ladakh',
    'Lakshadweep',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Puducherry',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
  ];
}
