import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/app/di/injection.dart';
import 'package:koshilc_user/app/router/app_router.dart';
import 'package:koshilc_user/core/router/app_routes.dart';
import 'package:koshilc_user/features/cart/presentation/pages/cart_screen.dart';
import 'package:koshilc_user/features/explore/presentation/pages/explore_screen.dart';
import 'package:koshilc_user/features/home/presentation/pages/home_screen.dart';
import 'package:koshilc_user/features/onboarding/data/repositories/in_memory_onboarding_repository.dart';
import 'package:koshilc_user/features/onboarding/presentation/pages/onboarding_screen.dart';
import 'package:koshilc_user/features/product_details/presentation/pages/product_details_screen.dart';
import 'package:koshilc_user/features/profile/presentation/pages/profile_screen.dart';
import 'package:koshilc_user/features/splash/presentation/pages/splash_screen.dart';
import 'package:koshilc_user/features/wishlist/presentation/pages/wishlist_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  tearDown(resetDependencies);

  group('Splash routing', () {
    testWidgets('first launch goes from splash to onboarding', (tester) async {
      registerTestDependencies();
      await pumpKoshalicApp(tester);
      expect(find.byType(SplashScreen), findsOneWidget);

      await pumpFor(tester, testSplashDuration + AppRouter.fadeDuration * 2);

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });

    testWidgets('returning user goes from splash to home', (tester) async {
      registerTestDependencies(
        onboardingRepository: InMemoryOnboardingRepository(
          hasCompletedOnboarding: true,
        ),
      );
      await pumpKoshalicApp(tester);

      await pumpFor(tester, testSplashDuration + AppRouter.fadeDuration * 2);

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('root path redirects to splash', (tester) async {
      registerTestDependencies();
      await pumpKoshalicApp(tester, initialLocation: '/');
      expect(find.byType(SplashScreen), findsOneWidget);

      // Let the splash finish so no timers outlive the test.
      await pumpFor(tester, testSplashDuration + AppRouter.fadeDuration * 2);
    });
  });

  group('Shell routes', () {
    final cases = {
      AppRoutes.home: HomeScreen,
      AppRoutes.explore: ExploreScreen,
      AppRoutes.wishlist: WishlistScreen,
      AppRoutes.cart: CartScreen,
      AppRoutes.profile: ProfileScreen,
    };

    for (final entry in cases.entries) {
      testWidgets('${entry.key} shows ${entry.value}', (tester) async {
        registerTestDependencies();
        await pumpKoshalicApp(tester, initialLocation: entry.key);
        expect(find.byType(entry.value), findsOneWidget);
      });
    }

    testWidgets('bottom navigation switches tabs', (tester) async {
      registerTestDependencies();
      await pumpKoshalicApp(tester, initialLocation: AppRoutes.home);

      await tester.tap(find.bySemanticsLabel('Explore'));
      await pumpFor(tester, const Duration(milliseconds: 300));
      expect(find.byType(ExploreScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Bag'));
      await pumpFor(tester, const Duration(milliseconds: 300));
      expect(find.byType(CartScreen), findsOneWidget);
    });
  });

  group('Product details route', () {
    testWidgets('passes the product id from the path', (tester) async {
      registerTestDependencies();
      await pumpKoshalicApp(
        tester,
        initialLocation: AppRoutes.productDetailsPath('sbp-001'),
      );

      final screen = tester.widget<ProductDetailsScreen>(
        find.byType(ProductDetailsScreen),
      );
      expect(screen.productId, 'sbp-001');
      await tester.pump();
      expect(find.text('Maroon Bandha Cotton Saree'), findsOneWidget);
    });
  });

  group('Unknown routes', () {
    testWidgets('show a not-found page that leads home', (tester) async {
      registerTestDependencies();
      await pumpKoshalicApp(tester, initialLocation: '/does-not-exist');

      expect(find.text('Page not found'), findsOneWidget);

      await tester.tap(find.text('Go to home'));
      await pumpFor(tester, AppRouter.fadeDuration * 2);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });
}
