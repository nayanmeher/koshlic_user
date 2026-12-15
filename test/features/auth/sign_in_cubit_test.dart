import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:koshilc_user/features/auth/domain/repositories/auth_repository.dart';
import 'package:koshilc_user/features/auth/presentation/cubit/sign_in_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  const email = 'asha@example.in';
  const codeStep = SignInState(status: SignInStatus.enterCode, email: email);

  late StreamController<AuthUser?> session;

  setUp(() {
    repository = _MockAuthRepository();
    session = StreamController<AuthUser?>();
    when(() => repository.watchUser()).thenAnswer((_) => session.stream);
    when(() => repository.sendEmailCode(any())).thenAnswer((_) async {});
    when(
      () => repository.verifyEmailCode(
        email: any(named: 'email'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async => const AuthUser(id: 'u1', email: email));
  });

  blocTest<SignInCubit, SignInState>(
    'rejects an invalid email without calling the backend',
    build: () => SignInCubit(repository),
    act: (cubit) => cubit.submitEmail('not-an-email'),
    expect: () => [
      const SignInState(
        email: 'not-an-email',
        errorMessage: SignInCubit.invalidEmailMessage,
      ),
    ],
    verify: (_) => verifyNever(() => repository.sendEmailCode(any())),
  );

  blocTest<SignInCubit, SignInState>(
    'sends a code and moves to the code step',
    build: () => SignInCubit(repository),
    act: (cubit) => cubit.submitEmail(' Asha@Example.in '),
    expect: () => [
      const SignInState(status: SignInStatus.sendingCode, email: email),
      codeStep,
    ],
  );

  blocTest<SignInCubit, SignInState>(
    'stays on the email step with the message when sending fails',
    build: () {
      when(() => repository.sendEmailCode(any()))
          .thenThrow(const NetworkFailure());
      return SignInCubit(repository);
    },
    act: (cubit) => cubit.submitEmail(email),
    expect: () => [
      const SignInState(status: SignInStatus.sendingCode, email: email),
      SignInState(email: email, errorMessage: const NetworkFailure().message),
    ],
  );

  blocTest<SignInCubit, SignInState>(
    'signs in with a valid code',
    build: () => SignInCubit(repository),
    seed: () => codeStep,
    act: (cubit) => cubit.submitCode('123 456'),
    expect: () => [
      const SignInState(status: SignInStatus.verifying, email: email),
      const SignInState(status: SignInStatus.signedIn, email: email),
    ],
    verify: (_) =>
        verify(() => repository.verifyEmailCode(email: email, code: '123456'))
            .called(1),
  );

  blocTest<SignInCubit, SignInState>(
    'asks for the code again when it is too short',
    build: () => SignInCubit(repository),
    seed: () => codeStep,
    act: (cubit) => cubit.submitCode('12'),
    expect: () => [
      codeStep.copyWith(errorMessage: SignInCubit.invalidCodeMessage),
    ],
  );

  blocTest<SignInCubit, SignInState>(
    'shows the failure when the code is wrong',
    build: () {
      when(
        () => repository.verifyEmailCode(
          email: any(named: 'email'),
          code: any(named: 'code'),
        ),
      ).thenThrow(const AuthFailure('Wrong code'));
      return SignInCubit(repository);
    },
    seed: () => codeStep,
    act: (cubit) => cubit.submitCode('000000'),
    expect: () => [
      const SignInState(status: SignInStatus.verifying, email: email),
      codeStep.copyWith(errorMessage: 'Wrong code'),
    ],
  );

  blocTest<SignInCubit, SignInState>(
    'resends the code and confirms it',
    build: () => SignInCubit(repository),
    seed: () => codeStep,
    act: (cubit) => cubit.resendCode(),
    expect: () => [
      const SignInState(status: SignInStatus.verifying, email: email),
      codeStep.copyWith(codeResent: true),
    ],
  );

  blocTest<SignInCubit, SignInState>(
    'goes back to the email step',
    build: () => SignInCubit(repository),
    seed: () => codeStep,
    act: (cubit) => cubit.changeEmail(),
    expect: () => [const SignInState(email: email)],
  );

  blocTest<SignInCubit, SignInState>(
    'finishes when the customer taps the link in the email instead',
    build: () => SignInCubit(repository),
    seed: () => codeStep,
    act: (_) => session.add(const AuthUser(id: 'u1', email: email)),
    expect: () => [
      const SignInState(status: SignInStatus.signedIn, email: email),
    ],
  );
}
