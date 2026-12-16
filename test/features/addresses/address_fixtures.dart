import 'package:koshilc_user/features/addresses/domain/entities/address.dart';

Address testAddress({
  String? id,
  String name = 'Asha Meher',
  String? label,
  bool isDefault = false,
}) => Address(
  id: id,
  label: label,
  fullName: name,
  phone: '9876543210',
  line1: '12 Weavers Lane',
  landmark: 'Samaleswari Temple',
  city: 'Sambalpur',
  state: 'Odisha',
  postalCode: '768001',
  isDefault: isDefault,
);
