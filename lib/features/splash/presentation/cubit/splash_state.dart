part of 'splash_cubit.dart';

/// Where the app should go once the splash has finished.
enum SplashDestination { onboarding, home }

sealed class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object?> get props => [];
}

final class SplashInitial extends SplashState {
  const SplashInitial();
}

final class SplashLoading extends SplashState {
  const SplashLoading();
}

final class SplashResolved extends SplashState {
  const SplashResolved(this.destination);

  final SplashDestination destination;

  @override
  List<Object?> get props => [destination];
}
