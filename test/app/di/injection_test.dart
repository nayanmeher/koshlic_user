import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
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
  });
}
