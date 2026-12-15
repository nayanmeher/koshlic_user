import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';

part 'account_state.dart';

/// Shows who is signed in on the Profile tab and handles sign-out. Follows
/// the session, so it updates as soon as the customer signs in or out.
class AccountCubit extends Cubit<AccountState> {
  AccountCubit(this._repository) : super(_stateFor(_repository.currentUser)) {
    _subscription = _repository.watchUser().listen(
      (user) => emit(_stateFor(user)),
    );
  }

  final AuthRepository _repository;
  late final StreamSubscription<AuthUser?> _subscription;

  Future<void> signOut() async {
    if (state.status != AccountStatus.signedIn) return;
    final previous = state;
    emit(AccountState(status: AccountStatus.signingOut, user: state.user));
    try {
      await _repository.signOut();
      emit(const AccountState());
    } catch (error) {
      emit(
        AccountState(
          status: previous.status,
          user: previous.user,
          errorMessage: error is Failure
              ? error.message
              : const UnexpectedFailure().message,
        ),
      );
    }
  }

  static AccountState _stateFor(AuthUser? user) => user == null
      ? const AccountState()
      : AccountState(status: AccountStatus.signedIn, user: user);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
