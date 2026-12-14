import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:koshilc_user/app/di/injection.dart';
import 'package:koshilc_user/core/router/app_routes.dart';
import 'package:koshilc_user/features/home/presentation/pages/home_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  tearDown(resetDependencies);

  const pageTransition = Duration(milliseconds: 1100);

  testWidgets('Continue walks through all pages, then Get Started goes home', (
    tester,
  ) async {
    final repository = registerTestDependencies();
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.onboarding);
    await pumpFor(tester, const Duration(milliseconds: 100));

    expect(find.text('Discover Sambalpuri Heritage'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await pumpFor(tester, pageTransition);
    expect(
      find.text('Explore Collections from Independent Vendors'),
      findsOneWidget,
    );

    await tester.tap(find.text('Continue'));
    await pumpFor(tester, pageTransition);
    expect(
      find.text('Experience Traditional Fashion, Delivered to Your Door'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await pumpFor(tester, pageTransition);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(await repository.hasCompletedOnboarding(), isTrue);
  });

  testWidgets('swiping changes the page and updates the button', (
    tester,
  ) async {
    registerTestDependencies();
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.onboarding);
    await pumpFor(tester, const Duration(milliseconds: 100));

    final pager = find.byType(PageView);
    for (var i = 0; i < 2; i++) {
      await tester.fling(pager, const Offset(-300, 0), 1000);
      await pumpFor(tester, pageTransition);
    }

    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Skip completes onboarding and goes home', (tester) async {
    final repository = registerTestDependencies();
    await pumpKoshalicApp(tester, initialLocation: AppRoutes.onboarding);
    await pumpFor(tester, const Duration(milliseconds: 100));

    await tester.tap(find.text('Skip'));
    await pumpFor(tester, pageTransition);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(await repository.hasCompletedOnboarding(), isTrue);
  });
}
