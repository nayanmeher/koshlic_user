import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/network/dio_factory.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/cubit/sign_in_cubit.dart';
import '../../features/onboarding/data/datasources/onboarding_local_data_source.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/splash/presentation/cubit/splash_cubit.dart';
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
    ..registerFactory<AccountCubit>(() => AccountCubit(getIt<AuthRepository>()))
    // Navigation.
    ..registerLazySingleton<GoRouter>(
      AppRouter.create,
      dispose: (router) => router.dispose(),
    );
}

/// Clears all registrations. Intended for tests.
Future<void> resetDependencies() => getIt.reset();
