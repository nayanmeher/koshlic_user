import 'package:equatable/equatable.dart';

/// A delivery address in India.
class Address extends Equatable {
  const Address({
    this.id,
    this.label,
    required this.fullName,
    required this.phone,
    required this.line1,
    this.line2,
    this.landmark,
    required this.city,
    required this.state,
    required this.postalCode,
    this.isDefault = false,
  });

  /// Null until the address is saved.
  final String? id;

  /// What the customer calls it, e.g. "Home".
  final String? label;
  final String fullName;

  /// Ten digits, without the country code.
  final String phone;
  final String line1;
  final String? line2;
  final String? landmark;
  final String city;
  final String state;

  /// Six-digit PIN code.
  final String postalCode;

  /// Chosen first at checkout. A customer has one default address.
  final bool isDefault;

  /// The place, without the name and phone, one entry per printed line.
  List<String> get lines => [
    line1,
    ?line2,
    if (landmark != null) 'Near $landmark',
    '$city, $state $postalCode',
  ];

  Address copyWith({String? id, bool? isDefault}) => Address(
    id: id ?? this.id,
    label: label,
    fullName: fullName,
    phone: phone,
    line1: line1,
    line2: line2,
    landmark: landmark,
    city: city,
    state: state,
    postalCode: postalCode,
    isDefault: isDefault ?? this.isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    label,
    fullName,
    phone,
    line1,
    line2,
    landmark,
    city,
    state,
    postalCode,
    isDefault,
  ];
}
