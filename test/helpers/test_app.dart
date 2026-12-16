import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/app/app.dart';
import 'package:koshilc_user/app/di/injection.dart';
import 'package:koshilc_user/app/router/app_router.dart';
import 'package:koshilc_user/core/router/app_routes.dart';
import 'package:koshilc_user/features/addresses/domain/repositories/address_repository.dart';
import 'package:koshilc_user/features/auth/domain/repositories/auth_repository.dart';
import 'package:koshilc_user/features/auth/presentation/cubit/sign_in_cubit.dart';
import 'package:koshilc_user/features/cart/domain/repositories/cart_repository.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/product_repository.dart';
import 'package:koshilc_user/features/onboarding/data/repositories/in_memory_onboarding_repository.dart';
import 'package:koshilc_user/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:koshilc_user/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:koshilc_user/features/profile/presentation/cubit/account_cubit.dart';
import 'package:koshilc_user/features/search/data/repositories/in_memory_search_history_repository.dart';
import 'package:koshilc_user/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:koshilc_user/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_auth_repository.dart';

const testSplashDuration = Duration(milliseconds: 100);

/// Registers the dependencies the router needs, with a short splash.
/// Shopping features use the in-memory sample catalogue unless a
/// repository is given.
OnboardingRepository registerTestDependencies({
  OnboardingRepository? onboardingRepository,
  AuthRepository? authRepository,
  ProductRepository? productRepository,
  WishlistRepository? wishlistRepository,
  CartRepository? cartRepository,
  AddressRepository? addressRepository,
}) {
  final repository = onboardingRepository ?? InMemoryOnboardingRepository();
  getIt
    ..registerSingleton<OnboardingRepository>(repository)
    ..registerFactory<SplashCubit>(
      () => SplashCubit(
        getIt<OnboardingRepository>(),
        minimumDisplayDuration: testSplashDuration,
      ),
    )
    ..registerFactory<OnboardingCubit>(
      () => OnboardingCubit(getIt<OnboardingRepository>()),
    )
    ..registerSingleton<AuthRepository>(authRepository ?? FakeAuthRepository())
    ..registerFactory<SignInCubit>(() => SignInCubit(getIt<AuthRepository>()))
    ..registerFactory<AccountCubit>(
      () => AccountCubit(getIt<AuthRepository>()),
    );
  registerShoppingDependencies(
    products: productRepository,
    wishlist: wishlistRepository,
    cart: cartRepository,
    addresses: addressRepository,
    searchHistory: InMemorySearchHistoryRepository(),
  );
  return repository;
}

/// Uses a typical Android phone viewport (393 x 852 dp).
void usePhoneViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
}

/// Pumps the full app at [initialLocation].
Future<void> pumpKoshalicApp(
  WidgetTester tester, {
  String initialLocation = AppRoutes.splash,
}) async {
  usePhoneViewport(tester);
  final router = AppRouter.create(initialLocation: initialLocation);
  addTearDown(router.dispose);
  await tester.pumpWidget(KoshalicApp(router: router));
  await tester.pump();
}

/// Advances time without waiting for endless animations (the brand loader
/// repeats forever, so `pumpAndSettle` would time out).
Future<void> pumpFor(WidgetTester tester, Duration duration) async {
  const step = Duration(milliseconds: 50);
  var elapsed = Duration.zero;
  while (elapsed < duration) {
    await tester.pump(step);
    elapsed += step;
  }
}
