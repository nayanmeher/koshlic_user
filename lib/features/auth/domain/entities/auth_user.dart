import 'package:equatable/equatable.dart';

/// The signed-in customer.
final class AuthUser extends Equatable {
  const AuthUser({required this.id, this.email, this.fullName});

  final String id;
  final String? email;
  final String? fullName;

  @override
  List<Object?> get props => [id, email, fullName];
}
