import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:koshilc_user/features/addresses/data/repositories/address_repository_impl.dart';
import 'package:koshilc_user/features/addresses/domain/repositories/address_repository.dart';
import 'package:koshilc_user/features/addresses/presentation/cubit/address_form_cubit.dart';
import 'package:koshilc_user/features/addresses/presentation/cubit/addresses_cubit.dart';
import 'package:koshilc_user/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:koshilc_user/features/checkout/presentation/cubit/checkout_cubit.dart';
import 'package:koshilc_user/features/orders/data/repositories/order_repository_impl.dart';
import 'package:koshilc_user/features/orders/domain/repositories/order_repository.dart';
import 'package:koshilc_user/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:koshilc_user/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:koshilc_user/features/cart/domain/repositories/cart_repository.dart';
import 'package:koshilc_user/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:koshilc_user/features/catalog/data/repositories/in_memory_product_repository.dart';
import 'package:koshilc_user/features/catalog/data/repositories/category_repository_impl.dart';
import 'package:koshilc_user/features/catalog/data/repositories/product_repository_impl.dart';
import 'package:koshilc_user/features/catalog/data/repositories/promotion_repository_impl.dart';
import 'package:koshilc_user/features/catalog/data/repositories/vendor_repository_impl.dart';
import 'package:koshilc_user/features/catalog/domain/entities/product_query.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/category_repository.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/product_repository.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/promotion_repository.dart';
import 'package:koshilc_user/features/catalog/domain/repositories/vendor_repository.dart';
import 'package:koshilc_user/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:koshilc_user/features/home/presentation/cubit/home_cubit.dart';
import 'package:koshilc_user/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:koshilc_user/features/product_details/presentation/cubit/product_details_cubit.dart';
import 'package:koshilc_user/features/product_listing/presentation/cubit/product_listing_cubit.dart';
import 'package:koshilc_user/features/search/data/repositories/search_history_repository_impl.dart';
import 'package:koshilc_user/features/search/domain/repositories/search_history_repository.dart';
import 'package:koshilc_user/features/search/presentation/cubit/search_cubit.dart';
import 'package:koshilc_user/features/vendor_storefront/presentation/cubit/vendor_storefront_cubit.dart';
import 'package:koshilc_user/features/wishlist/data/repositories/wishlist_repository_impl.dart';
import 'package:koshilc_user/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:koshilc_user/features/wishlist/domain/usecases/move_wishlist_item_to_bag.dart';
import 'package:koshilc_user/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:go_router/go_router.dart';
import 'package:koshilc_user/app/di/injection.dart';
import 'package:koshilc_user/core/config/app_config.dart';
import 'package:koshilc_user/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:koshilc_user/features/auth/domain/repositories/auth_repository.dart';
import 'package:koshilc_user/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:koshilc_user/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:koshilc_user/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:koshilc_user/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    configureDependencies(config: const AppConfig(apiBaseUrl: ''));
  });
  tearDown(resetDependencies);

  test('registers core services, repositories and the router', () {
    expect(getIt<AppConfig>(), const AppConfig(apiBaseUrl: ''));
    expect(getIt<Dio>(), same(getIt<Dio>()));
    expect(getIt<OnboardingRepository>(), same(getIt<OnboardingRepository>()));
    expect(getIt<GoRouter>(), isA<GoRouter>());
  });

  test('uses the persistent onboarding repository', () async {
    final repository = getIt<OnboardingRepository>();
    expect(repository, isA<OnboardingRepositoryImpl>());

    expect(await repository.hasCompletedOnboarding(), isFalse);
    await repository.completeOnboarding();

    // A fresh container reads the same device storage, as after a restart.
    await resetDependencies();
    configureDependencies(config: const AppConfig(apiBaseUrl: ''));
    expect(
      await getIt<OnboardingRepository>().hasCompletedOnboarding(),
      isTrue,
    );
  });

  test('provides a fresh cubit instance on every lookup', () async {
    final first = getIt<SplashCubit>();
    final second = getIt<SplashCubit>();
    expect(first, isNot(same(second)));

    final onboarding = getIt<OnboardingCubit>();
    expect(onboarding, isNot(same(getIt<OnboardingCubit>())));

    await Future.wait([first.close(), second.close(), onboarding.close()]);
  });

  test('registers the shopping repositories and cubits', () async {
    expect(getIt<ProductRepository>(), isA<InMemoryProductRepository>());
    expect(getIt<ProductRepository>(), same(getIt<ProductRepository>()));
    expect(getIt<CartRepository>(), same(getIt<CartRepository>()));
    expect(getIt<WishlistRepository>(), same(getIt<WishlistRepository>()));
    expect(
      getIt<SearchHistoryRepository>(),
      isA<SearchHistoryRepositoryImpl>(),
    );
    expect(getIt<MoveWishlistItemToBag>(), isA<MoveWishlistItemToBag>());

    final cubits = <Cubit<Object?>>[
      getIt<HomeCubit>(),
      getIt<ExploreCubit>(),
      getIt<SearchCubit>(),
      getIt<WishlistCubit>(),
      getIt<CartCubit>(),
      getIt<NotificationsCubit>(),
      getIt<AddressesCubit>(),
      getIt<AddressFormCubit>(),
      getIt<CheckoutCubit>(),
      getIt<OrdersCubit>(),
      getIt<OrderDetailsCubit>(param1: 'o-1'),
      getIt<ProductDetailsCubit>(param1: 'sbp-001'),
      getIt<VendorStorefrontCubit>(param1: 'v-1'),
      getIt<ProductListingCubit>(
        param1: 'Sarees',
        param2: const ProductQuery(),
      ),
    ];
    expect(getIt<HomeCubit>(), isNot(same(cubits.first)));
    await Future.wait([for (final c in cubits) c.close()]);
  });

  test('registers no Supabase client until one is configured', () {
    expect(getIt.isRegistered<SupabaseClient>(), isFalse);
    expect(getIt<AuthRepository>(), isA<UnavailableAuthRepository>());
  });

  test('registers the Supabase client it is given', () async {
    await resetDependencies();
    final client = SupabaseClient(
      'https://example-ref.supabase.co',
      'anon-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(client.dispose);
    configureDependencies(
      config: const AppConfig(apiBaseUrl: ''),
      supabaseClient: client,
    );
    expect(getIt<SupabaseClient>(), same(client));
    expect(getIt<AuthRepository>(), isA<AuthRepositoryImpl>());
    expect(getIt<ProductRepository>(), isA<ProductRepositoryImpl>());
    expect(getIt<CategoryRepository>(), isA<CategoryRepositoryImpl>());
    expect(getIt<VendorRepository>(), isA<VendorRepositoryImpl>());
    expect(getIt<PromotionRepository>(), isA<PromotionRepositoryImpl>());
    expect(getIt<WishlistRepository>(), isA<WishlistRepositoryImpl>());
    expect(getIt<CartRepository>(), isA<CartRepositoryImpl>());
    expect(getIt<AddressRepository>(), isA<AddressRepositoryImpl>());
    expect(getIt<OrderRepository>(), isA<OrderRepositoryImpl>());
  });
}
