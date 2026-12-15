import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/auth/presentation/pages/sign_in_screen.dart';
import '../../features/cart/presentation/pages/cart_screen.dart';
import '../../features/explore/presentation/pages/explore_screen.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/onboarding/presentation/pages/onboarding_screen.dart';
import '../../features/product_details/presentation/pages/product_details_screen.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/splash/presentation/cubit/splash_cubit.dart';
import '../../features/splash/presentation/pages/splash_screen.dart';
import '../../features/wishlist/presentation/pages/wishlist_screen.dart';
import '../di/injection.dart';
import '../../core/router/app_routes.dart';
import 'app_shell.dart';

/// Builds the app's [GoRouter].
///
/// Cubits are resolved from GetIt per route, so tests can register fakes.
abstract final class AppRouter {
  static GoRouter create({String initialLocation = AppRoutes.splash}) {
    return GoRouter(
      initialLocation: initialLocation,
      debugLogDiagnostics: false,
      routes: [
        GoRoute(path: '/', redirect: (_, _) => AppRoutes.splash),
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<SplashCubit>(),
            child: const SplashScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          pageBuilder: (context, state) => _fadePage(
            state,
            BlocProvider(
              create: (_) => getIt<OnboardingCubit>()..loadSlides(),
              child: const OnboardingScreen(),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.productDetails,
          builder: (context, state) => ProductDetailsScreen(
            productId: state.pathParameters[AppRoutes.productIdParam]!,
          ),
        ),
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<SignInCubit>(),
            child: const SignInScreen(),
          ),
        ),
        StatefulShellRoute.indexedStack(
          pageBuilder: (context, state, shell) =>
              _fadePage(state, AppShell(navigationShell: shell)),
          branches: [
            _tab(AppRoutes.home, const HomeScreen()),
            _tab(AppRoutes.explore, const ExploreScreen()),
            _tab(AppRoutes.wishlist, const WishlistScreen()),
            _tab(AppRoutes.cart, const CartScreen()),
            _tab(
              AppRoutes.profile,
              BlocProvider(
                create: (_) => getIt<AccountCubit>(),
                child: const ProfileScreen(),
              ),
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: SafeArea(
          child: AppErrorView(
            title: 'Page not found',
            message: 'We could not find the page you were looking for.',
            retryLabel: 'Go to home',
            onRetry: () => context.go(AppRoutes.home),
          ),
        ),
      ),
    );
  }

  /// Soft cross-fade used when the app hands over between top-level flows
  /// (splash -> onboarding -> home), instead of the platform slide.
  static Page<void> _fadePage(GoRouterState state, Widget child) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: fadeDuration,
        reverseTransitionDuration: fadeDuration,
        transitionsBuilder: (context, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
        child: child,
      );

  static const Duration fadeDuration = Duration(milliseconds: 500);

  static StatefulShellBranch _tab(String path, Widget screen) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: (_, _) => screen)],
      );
}
