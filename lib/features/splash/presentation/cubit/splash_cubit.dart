import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../onboarding/domain/repositories/onboarding_repository.dart';

part 'splash_state.dart';

/// Decides the first screen after launch, keeping the splash visible for at
/// least [minimumDisplayDuration] so the brand moment never flickers.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit(
    this._onboardingRepository, {
    this.minimumDisplayDuration = const Duration(milliseconds: 2200),
  }) : super(const SplashInitial());

  final OnboardingRepository _onboardingRepository;
  final Duration minimumDisplayDuration;

  Future<void> start() async {
    if (state is! SplashInitial) return;
    emit(const SplashLoading());

    final results = await Future.wait<bool>([
      _hasCompletedOnboarding(),
      Future<bool>.delayed(minimumDisplayDuration, () => true),
    ]);
    if (isClosed) return;

    emit(
      SplashResolved(
        results.first ? SplashDestination.home : SplashDestination.onboarding,
      ),
    );
  }

  /// Falls back to showing onboarding if the flag cannot be read.
  Future<bool> _hasCompletedOnboarding() async {
    try {
      return await _onboardingRepository.hasCompletedOnboarding();
    } catch (_) {
      return false;
    }
  }
}
