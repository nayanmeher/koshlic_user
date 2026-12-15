import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:koshilc_user/features/profile/presentation/cubit/account_cubit.dart';

import '../../helpers/fake_auth_repository.dart';

void main() {
  const user = AuthUser(id: 'u1', email: 'asha@example.in');

  test('starts as a guest when nobody is signed in', () async {
    final cubit = AccountCubit(FakeAuthRepository());
    expect(cubit.state, const AccountState());
    await cubit.close();
  });

  test('restores a saved session', () async {
    final cubit = AccountCubit(FakeAuthRepository(signedInAs: user));
    expect(
      cubit.state,
      const AccountState(status: AccountStatus.signedIn, user: user),
    );
    await cubit.close();
  });

  test('follows sign-in and sign-out', () async {
    final repository = FakeAuthRepository();
    final cubit = AccountCubit(repository);
    await repository.sendEmailCode(user.email!);
    await repository.verifyEmailCode(
      email: user.email!,
      code: FakeAuthRepository.validCode,
    );
    await pumpEventQueue();
    expect(cubit.state.status, AccountStatus.signedIn);

    await cubit.signOut();
    await pumpEventQueue();
    expect(cubit.state, const AccountState());
    await cubit.close();
  });
}
