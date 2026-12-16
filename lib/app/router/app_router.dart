import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/widgets.dart';
import '../../features/addresses/presentation/cubit/address_form_cubit.dart';
import '../../features/addresses/presentation/cubit/addresses_cubit.dart';
import '../../features/addresses/presentation/pages/address_form_screen.dart';
import '../../features/addresses/presentation/pages/addresses_screen.dart';
import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/auth/presentation/pages/sign_in_screen.dart';
import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../features/cart/presentation/pages/cart_screen.dart';
import '../../features/catalog/domain/entities/product_query.dart';
import '../../features/checkout/presentation/cubit/checkout_cubit.dart';
import '../../features/checkout/presentation/pages/checkout_screen.dart';
import '../../features/explore/presentation/cubit/explore_cubit.dart';
import '../../features/explore/presentation/pages/explore_screen.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/notifications/presentation/pages/notifications_screen.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/onboarding/presentation/pages/onboarding_screen.dart';
import '../../features/orders/presentation/cubit/order_details_cubit.dart';
import '../../features/orders/presentation/cubit/orders_cubit.dart';
import '../../features/orders/presentation/pages/order_details_screen.dart';
import '../../features/orders/presentation/pages/orders_screen.dart';
import '../../features/product_details/presentation/cubit/product_details_cubit.dart';
import '../../features/product_details/presentation/pages/product_details_screen.dart';
import '../../features/product_listing/presentation/cubit/product_listing_cubit.dart';
import '../../features/product_listing/presentation/pages/product_listing_screen.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/splash/presentation/cubit/splash_cubit.dart';
import '../../features/search/presentation/cubit/search_cubit.dart';
import '../../features/search/presentation/pages/search_screen.dart';
import '../../features/splash/presentation/pages/splash_screen.dart';
import '../../features/vendor_storefront/presentation/cubit/vendor_storefront_cubit.dart';
import '../../features/vendor_storefront/presentation/pages/vendor_storefront_screen.dart';
import '../../features/wishlist/presentation/cubit/wishlist_cubit.dart';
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
          builder: (context, state) {
            final productId = state.pathParameters[AppRoutes.productIdParam]!;
            return BlocProvider(
              create: (_) =>
                  getIt<ProductDetailsCubit>(param1: productId)..load(),
              child: ProductDetailsScreen(productId: productId),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.productListing,
          builder: (context, state) {
            final params = state.uri.queryParameters;
            final query = ProductQuery(
              categoryId: params[AppRoutes.categoryParam],
              editId: params[AppRoutes.editParam],
              sort:
                  ProductSort.values.asNameMap()[params[AppRoutes.sortParam]] ??
                  ProductSort.featured,
            );
            return BlocProvider(
              create: (_) => getIt<ProductListingCubit>(
                param1: params[AppRoutes.titleParam] ?? 'Shop',
                param2: query,
              )..load(),
              child: const ProductListingScreen(),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.vendorStorefront,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<VendorStorefrontCubit>(
              param1: state.pathParameters[AppRoutes.vendorIdParam]!,
            )..load(),
            child: const VendorStorefrontScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.search,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<SearchCubit>()..loadRecentSearches(),
            child: const SearchScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<NotificationsCubit>()..load(),
            child: const NotificationsScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<SignInCubit>(),
            child: const SignInScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.addresses,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<AddressesCubit>()..load(),
            child: const AddressesScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.addressForm,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<AddressFormCubit>(
              param1: state.uri.queryParameters[AppRoutes.addressIdParam],
            )..load(),
            child: const AddressFormScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<CheckoutCubit>()..load(),
            child: const CheckoutScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.orders,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<OrdersCubit>()..load(),
            child: const OrdersScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.orderDetails,
          builder: (context, state) => BlocProvider(
            create: (_) => getIt<OrderDetailsCubit>(
              param1: state.pathParameters[AppRoutes.orderIdParam]!,
            )..load(),
            child: const OrderDetailsScreen(),
          ),
        ),
        StatefulShellRoute.indexedStack(
          pageBuilder: (context, state, shell) =>
              _fadePage(state, AppShell(navigationShell: shell)),
          branches: [
            _tab(
              AppRoutes.home,
              BlocProvider(
                create: (_) => getIt<HomeCubit>()..load(),
                child: const HomeScreen(),
              ),
            ),
            _tab(
              AppRoutes.explore,
              BlocProvider(
                create: (_) => getIt<ExploreCubit>()..load(),
                child: const ExploreScreen(),
              ),
            ),
            _tab(
              AppRoutes.wishlist,
              BlocProvider(
                create: (_) => getIt<WishlistCubit>()..watch(),
                child: const WishlistScreen(),
              ),
            ),
            _tab(
              AppRoutes.cart,
              BlocProvider(
                create: (_) => getIt<CartCubit>()..watch(),
                child: const CartScreen(),
              ),
            ),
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
