import '../../domain/entities/address.dart';

/// A row of `addresses`.
extension type AddressRowModel(Map<String, dynamic> json) {
  /// The columns a customer can edit.
  static Map<String, Object?> toRow(Address address) => {
    'label': address.label,
    'full_name': address.fullName,
    'phone': address.phone,
    'line1': address.line1,
    'line2': address.line2,
    'landmark': address.landmark,
    'city': address.city,
    'state': address.state,
    'postal_code': address.postalCode,
    'is_default': address.isDefault,
  };

  Address toEntity() => Address(
    id: json['id'] as String,
    label: json['label'] as String?,
    fullName: json['full_name'] as String,
    phone: json['phone'] as String,
    line1: json['line1'] as String,
    line2: json['line2'] as String?,
    landmark: json['landmark'] as String?,
    city: json['city'] as String,
    state: json['state'] as String,
    postalCode: json['postal_code'] as String,
    isDefault: json['is_default'] as bool,
  );
}
