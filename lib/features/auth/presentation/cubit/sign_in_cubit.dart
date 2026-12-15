import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/repositories/auth_repository.dart';

part 'sign_in_state.dart';

/// Email sign-in: send a one-time code, then check it. Tapping the link in
/// the same email also signs the customer in, which this cubit notices
/// through [AuthRepository.watchUser].
class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._repository) : super(const SignInState()) {
    _subscription = _repository.watchUser().listen((user) {
      if (user != null && state.status != SignInStatus.signedIn) {
        emit(state.copyWith(status: SignInStatus.signedIn));
      }
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<Object?> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _codePattern = RegExp(r'^\d{6,10}$');

  static const invalidEmailMessage = 'Please enter a valid email address.';
  static const invalidCodeMessage = 'Enter the code from the email.';

  Future<void> submitEmail(String rawEmail) async {
    if (state.isBusy) return;
    final email = rawEmail.trim().toLowerCase();
    if (!_emailPattern.hasMatch(email)) {
      emit(state.copyWith(email: email, errorMessage: invalidEmailMessage));
      return;
    }
    emit(state.copyWith(status: SignInStatus.sendingCode, email: email));
    try {
      await _repository.sendEmailCode(email);
      emit(state.copyWith(status: SignInStatus.enterCode));
    } catch (error) {
      emit(
        state.copyWith(
          status: SignInStatus.enterEmail,
          errorMessage: _messageFor(error),
        ),
      );
    }
  }

  Future<void> submitCode(String rawCode) async {
    if (state.status != SignInStatus.enterCode) return;
    final code = rawCode.replaceAll(RegExp(r'\s'), '');
    if (!_codePattern.hasMatch(code)) {
      emit(state.copyWith(errorMessage: invalidCodeMessage));
      return;
    }
    emit(state.copyWith(status: SignInStatus.verifying));
    try {
      await _repository.verifyEmailCode(email: state.email, code: code);
      emit(state.copyWith(status: SignInStatus.signedIn));
    } catch (error) {
      emit(
        state.copyWith(
          status: SignInStatus.enterCode,
          errorMessage: _messageFor(error),
        ),
      );
    }
  }

  Future<void> resendCode() async {
    if (state.status != SignInStatus.enterCode) return;
    emit(state.copyWith(status: SignInStatus.verifying));
    try {
      await _repository.sendEmailCode(state.email);
      emit(state.copyWith(status: SignInStatus.enterCode, codeResent: true));
    } catch (error) {
      emit(
        state.copyWith(
          status: SignInStatus.enterCode,
          errorMessage: _messageFor(error),
        ),
      );
    }
  }

  /// Goes back to the email step, e.g. to fix a typo.
  void changeEmail() {
    if (state.isBusy) return;
    emit(state.copyWith(status: SignInStatus.enterEmail));
  }

  static String _messageFor(Object error) =>
      error is Failure ? error.message : const UnexpectedFailure().message;
}
