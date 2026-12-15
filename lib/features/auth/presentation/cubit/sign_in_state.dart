part of 'sign_in_cubit.dart';

enum SignInStatus { enterEmail, sendingCode, enterCode, verifying, signedIn }

final class SignInState extends Equatable {
  const SignInState({
    this.status = SignInStatus.enterEmail,
    this.email = '',
    this.errorMessage,
    this.codeResent = false,
  });

  final SignInStatus status;

  /// The address the code was (or will be) sent to.
  final String email;
  final String? errorMessage;

  /// True after the customer asked for a fresh code, to confirm it was sent.
  final bool codeResent;

  bool get isBusy =>
      status == SignInStatus.sendingCode || status == SignInStatus.verifying;

  bool get isCodeStep =>
      status == SignInStatus.enterCode || status == SignInStatus.verifying;

  SignInState copyWith({
    SignInStatus? status,
    String? email,
    String? errorMessage,
    bool codeResent = false,
  }) => SignInState(
    status: status ?? this.status,
    email: email ?? this.email,
    errorMessage: errorMessage,
    codeResent: codeResent,
  );

  @override
  List<Object?> get props => [status, email, errorMessage, codeResent];
}
