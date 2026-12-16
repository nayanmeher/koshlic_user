import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/network/dio_factory.dart';
import '../../features/addresses/data/datasources/address_remote_data_source.dart';
import '../../features/addresses/data/repositories/address_repository_impl.dart';
import '../../features/addresses/data/repositories/in_memory_address_repository.dart';
import '../../features/addresses/domain/repositories/address_repository.dart';
import '../../features/addresses/presentation/cubit/address_form_cubit.dart';
import '../../features/addresses/presentation/cubit/addresses_cubit.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/cart/data/datasources/cart_remote_data_source.dart';
import '../../features/cart/data/repositories/cart_repository_impl.dart';
import '../../features/cart/data/repositories/in_memory_cart_repository.dart';
import '../../features/cart/domain/repositories/cart_repository.dart';
import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../features/catalog/data/datasources/catalog_remote_data_source.dart';
import '../../features/catalog/data/repositories/category_repository_impl.dart';
import '../../features/catalog/data/repositories/in_memory_category_repository.dart';
import '../../features/catalog/data/repositories/in_memory_product_repository.dart';
import '../../features/catalog/data/repositories/in_memory_promotion_repository.dart';
import '../../features/catalog/data/repositories/in_memory_vendor_repository.dart';
import '../../features/catalog/data/repositories/product_repository_impl.dart';
import '../../features/catalog/data/repositories/promotion_repository_impl.dart';
import '../../features/catalog/data/repositories/vendor_repository_impl.dart';
import '../../features/catalog/domain/entities/product_query.dart';
import '../../features/catalog/domain/repositories/category_repository.dart';
import '../../features/catalog/domain/repositories/product_repository.dart';
import '../../features/catalog/domain/repositories/promotion_repository.dart';
import '../../features/catalog/domain/repositories/vendor_repository.dart';
import '../../features/checkout/presentation/cubit/checkout_cubit.dart';
import '../../features/explore/presentation/cubit/explore_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/notifications/data/repositories/in_memory_notification_repository.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/onboarding/data/datasources/onboarding_local_data_source.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/orders/data/datasources/order_remote_data_source.dart';
import '../../features/orders/data/repositories/in_memory_order_repository.dart';
import '../../features/orders/data/repositories/order_repository_impl.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../../features/orders/domain/usecases/place_order.dart';
import '../../features/orders/presentation/cubit/order_details_cubit.dart';
import '../../features/orders/presentation/cubit/orders_cubit.dart';
import '../../features/product_details/presentation/cubit/product_details_cubit.dart';
import '../../features/product_listing/presentation/cubit/product_listing_cubit.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/search/data/datasources/search_history_local_data_source.dart';
import '../../features/search/data/repositories/search_history_repository_impl.dart';
import '../../features/search/domain/repositories/search_history_repository.dart';
import '../../features/search/presentation/cubit/search_cubit.dart';
import '../../features/splash/presentation/cubit/splash_cubit.dart';
import '../../features/vendor_storefront/presentation/cubit/vendor_storefront_cubit.dart';
import '../../features/wishlist/data/datasources/wishlist_remote_data_source.dart';
import '../../features/wishlist/data/repositories/in_memory_wishlist_repository.dart';
import '../../features/wishlist/data/repositories/wishlist_repository_impl.dart';
import '../../features/wishlist/domain/repositories/wishlist_repository.dart';
import '../../features/wishlist/domain/usecases/move_wishlist_item_to_bag.dart';
import '../../features/wishlist/presentation/cubit/wishlist_cubit.dart';
import '../router/app_router.dart';

/// Global service locator.
final GetIt getIt = GetIt.instance;

/// Registers every dependency. Call once from `main` before `runApp`.
///
/// [supabaseClient] comes from `SupabaseBootstrap.initialize`. It is `null`
/// until the build is given Supabase keys, and then is not registered.
///
/// Lifetimes:
/// - services and repositories: lazy singletons;
/// - cubits: factories, so each screen gets a fresh instance that its
///   `BlocProvider` closes.
void configureDependencies({
  AppConfig? config,
  SupabaseClient? supabaseClient,
}) {
  if (supabaseClient != null) {
    getIt
      ..registerSingleton<SupabaseClient>(supabaseClient)
      ..registerLazySingleton<AuthRemoteDataSource>(
        () => SupabaseAuthRemoteDataSource(getIt<SupabaseClient>()),
      )
      ..registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(getIt<AuthRemoteDataSource>()),
      );
  } else {
    // No backend in this build: everyone browses as a guest.
    getIt.registerLazySingleton<AuthRepository>(UnavailableAuthRepository.new);
  }

  // Core.
  getIt
    ..registerSingleton<AppConfig>(
      config ?? AppConfig.fromEnvironment(enableNetworkLogs: kDebugMode),
    )
    ..registerLazySingleton<Dio>(() => DioFactory.create(getIt<AppConfig>()))
    ..registerLazySingleton<SharedPreferencesAsync>(SharedPreferencesAsync.new)
    // Data sources.
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => SharedPreferencesOnboardingLocalDataSource(
        getIt<SharedPreferencesAsync>(),
      ),
    )
    // Repositories.
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(getIt<OnboardingLocalDataSource>()),
    )
    // Presentation.
    ..registerFactory<SplashCubit>(
      () => SplashCubit(getIt<OnboardingRepository>()),
    )
    ..registerFactory<OnboardingCubit>(
      () => OnboardingCubit(getIt<OnboardingRepository>()),
    )
    ..registerFactory<SignInCubit>(() => SignInCubit(getIt<AuthRepository>()))
    ..registerFactory<AccountCubit>(
      () => AccountCubit(getIt<AuthRepository>()),
    );

  CatalogRemoteDataSource? catalog;
  ProductRepository? products;
  WishlistRepository? wishlist;
  CartRepository? cart;
  AddressRepository? addresses;
  OrderRepository? orders;
  if (supabaseClient != null) {
    catalog = SupabaseCatalogRemoteDataSource(supabaseClient);
    final wishlistItems = SupabaseWishlistRemoteDataSource(supabaseClient);
    final cartItems = SupabaseCartRemoteDataSource(supabaseClient);
    final addressRows = SupabaseAddressRemoteDataSource(supabaseClient);
    final orderRows = SupabaseOrderRemoteDataSource(supabaseClient);
    getIt
      ..registerSingleton<CatalogRemoteDataSource>(catalog)
      ..registerSingleton<WishlistRemoteDataSource>(wishlistItems)
      ..registerSingleton<CartRemoteDataSource>(cartItems)
      ..registerSingleton<AddressRemoteDataSource>(addressRows)
      ..registerSingleton<OrderRemoteDataSource>(orderRows);
    final auth = getIt<AuthRepository>();
    products = ProductRepositoryImpl(catalog);
    wishlist = WishlistRepositoryImpl(wishlistItems, products, auth);
    cart = CartRepositoryImpl(cartItems, products, auth);
    addresses = AddressRepositoryImpl(addressRows, auth);
    orders = OrderRepositoryImpl(orderRows, auth);
  }
  registerShoppingDependencies(
    products: products,
    categories: catalog == null ? null : CategoryRepositoryImpl(catalog),
    vendors: catalog == null ? null : VendorRepositoryImpl(catalog),
    promotions: catalog == null ? null : PromotionRepositoryImpl(catalog),
    wishlist: wishlist,
    cart: cart,
    addresses: addresses,
    orders: orders,
    searchHistory: SearchHistoryRepositoryImpl(
      SharedPreferencesSearchHistoryLocalDataSource(
        getIt<SharedPreferencesAsync>(),
      ),
    ),
  );

  // Navigation.
  getIt.registerLazySingleton<GoRouter>(
    AppRouter.create,
    dispose: (router) => router.dispose(),
  );
}

/// Registers the catalogue, wishlist, bag, address, order, search and
/// notifications repositories, use cases and cubits. Needs the
/// [AuthRepository] registered.
///
/// All but search and notifications come from Supabase when the build has
/// its keys, and from local data otherwise. Notifications stay in memory for
/// now. Tests call this with their own repositories.
void registerShoppingDependencies({
  ProductRepository? products,
  CategoryRepository? categories,
  VendorRepository? vendors,
  PromotionRepository? promotions,
  WishlistRepository? wishlist,
  CartRepository? cart,
  AddressRepository? addresses,
  OrderRepository? orders,
  NotificationRepository? notifications,
  required SearchHistoryRepository searchHistory,
}) {
  getIt
    // Repositories.
    ..registerLazySingleton<ProductRepository>(
      () => products ?? InMemoryProductRepository(),
    )
    ..registerLazySingleton<CategoryRepository>(
      () => categories ?? InMemoryCategoryRepository(),
    )
    ..registerLazySingleton<VendorRepository>(
      () => vendors ?? InMemoryVendorRepository(),
    )
    ..registerLazySingleton<PromotionRepository>(
      () => promotions ?? InMemoryPromotionRepository(),
    )
    ..registerLazySingleton<WishlistRepository>(
      () => wishlist ?? InMemoryWishlistRepository(),
    )
    ..registerLazySingleton<CartRepository>(
      () => cart ?? InMemoryCartRepository(),
    )
    ..registerLazySingleton<AddressRepository>(
      () => addresses ?? InMemoryAddressRepository(getIt<AuthRepository>()),
    )
    ..registerLazySingleton<OrderRepository>(
      () =>
          orders ??
          InMemoryOrderRepository(
            getIt<AuthRepository>(),
            getIt<AddressRepository>(),
            getIt<CartRepository>(),
          ),
    )
    ..registerLazySingleton<NotificationRepository>(
      () => notifications ?? InMemoryNotificationRepository(),
    )
    ..registerSingleton<SearchHistoryRepository>(searchHistory)
    // Use cases.
    ..registerLazySingleton<MoveWishlistItemToBag>(
      () => MoveWishlistItemToBag(
        getIt<WishlistRepository>(),
        getIt<CartRepository>(),
      ),
    )
    ..registerLazySingleton<PlaceOrder>(
      () => PlaceOrder(getIt<OrderRepository>(), getIt<CartRepository>()),
    )
    // Presentation.
    ..registerFactory<HomeCubit>(
      () => HomeCubit(
        products: getIt<ProductRepository>(),
        categories: getIt<CategoryRepository>(),
        vendors: getIt<VendorRepository>(),
        promotions: getIt<PromotionRepository>(),
        wishlist: getIt<WishlistRepository>(),
      ),
    )
    ..registerFactory<ExploreCubit>(
      () => ExploreCubit(getIt<CategoryRepository>()),
    )
    ..registerFactory<SearchCubit>(
      () => SearchCubit(
        products: getIt<ProductRepository>(),
        history: getIt<SearchHistoryRepository>(),
        wishlist: getIt<WishlistRepository>(),
      ),
    )
    ..registerFactoryParam<ProductListingCubit, String, ProductQuery>(
      (title, query) => ProductListingCubit(
        products: getIt<ProductRepository>(),
        wishlist: getIt<WishlistRepository>(),
        title: title,
        query: query,
      ),
    )
    ..registerFactoryParam<ProductDetailsCubit, String, void>(
      (productId, _) => ProductDetailsCubit(
        products: getIt<ProductRepository>(),
        vendors: getIt<VendorRepository>(),
        cart: getIt<CartRepository>(),
        wishlist: getIt<WishlistRepository>(),
        productId: productId,
      ),
    )
    ..registerFactoryParam<VendorStorefrontCubit, String, void>(
      (vendorId, _) => VendorStorefrontCubit(
        vendors: getIt<VendorRepository>(),
        products: getIt<ProductRepository>(),
        wishlist: getIt<WishlistRepository>(),
        vendorId: vendorId,
      ),
    )
    ..registerFactory<WishlistCubit>(
      () => WishlistCubit(
        products: getIt<ProductRepository>(),
        wishlist: getIt<WishlistRepository>(),
        moveToBag: getIt<MoveWishlistItemToBag>(),
      ),
    )
    ..registerFactory<CartCubit>(() => CartCubit(getIt<CartRepository>()))
    ..registerFactory<AddressesCubit>(
      () => AddressesCubit(getIt<AddressRepository>()),
    )
    ..registerFactoryParam<AddressFormCubit, String?, void>(
      (addressId, _) =>
          AddressFormCubit(getIt<AddressRepository>(), addressId: addressId),
    )
    ..registerFactory<CheckoutCubit>(
      () => CheckoutCubit(
        addresses: getIt<AddressRepository>(),
        cart: getIt<CartRepository>(),
        placeOrder: getIt<PlaceOrder>(),
      ),
    )
    ..registerFactory<OrdersCubit>(() => OrdersCubit(getIt<OrderRepository>()))
    ..registerFactoryParam<OrderDetailsCubit, String, void>(
      (orderId, _) =>
          OrderDetailsCubit(getIt<OrderRepository>(), orderId: orderId),
    )
    ..registerFactory<NotificationsCubit>(
      () => NotificationsCubit(getIt<NotificationRepository>()),
    );
}

/// Clears all registrations. Intended for tests.
Future<void> resetDependencies() => getIt.reset();
