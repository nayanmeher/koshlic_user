import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/app/di/injection.dart';
import 'package:koshilc_user/core/router/app_routes.dart';
import 'package:koshilc_user/features/auth/presentation/pages/sign_in_screen.dart';
import 'package:koshilc_user/features/profile/presentation/pages/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/test_app.dart';

void main() {
  tearDown(resetDependencies);

  testWidgets('a guest signs in with an emailed code, then signs out', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    registerTestDependencies(authRepository: auth);
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.profile);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('signIn.email')),
      'Asha@Example.in',
    );
    await tester.tap(find.text('Send sign-in email'));
    await tester.pumpAndSettle();
    expect(auth.sentTo, ['asha@example.in']);
    expect(find.text('Check your email'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('signIn.code')), '000000');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('wrong or has expired'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('signIn.code')),
      FakeAuthRepository.validCode,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsNothing);
    expect(find.text('Signed in as asha@example.in.'), findsOneWidget);

    // Sign out sits below the profile menu.
    await tester.scrollUntilVisible(find.text('Sign out'), 200);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Sign in'),
      -200,
    );
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });
}
