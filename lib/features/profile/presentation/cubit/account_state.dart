part of 'account_cubit.dart';

enum AccountStatus { guest, signedIn, signingOut }

final class AccountState extends Equatable {
  const AccountState({
    this.status = AccountStatus.guest,
    this.user,
    this.errorMessage,
  });

  final AccountStatus status;
  final AuthUser? user;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, user, errorMessage];
}
