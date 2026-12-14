import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/onboarding_slide.dart';
import '../../domain/repositories/onboarding_repository.dart';

part 'onboarding_state.dart';

/// Drives the onboarding pager: loading slides, tracking the visible page,
/// and recording completion.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  final OnboardingRepository _repository;

  Future<void> loadSlides() async {
    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      final slides = await _repository.getSlides();
      if (slides.isEmpty) {
        // Nothing to show: treat onboarding as done rather than blocking.
        await _complete();
        return;
      }
      emit(
        state.copyWith(
          status: OnboardingStatus.ready,
          slides: slides,
          currentIndex: 0,
        ),
      );
    } on Failure catch (failure) {
      _emitFailure(failure.message);
    } catch (_) {
      _emitFailure(const UnexpectedFailure().message);
    }
  }

  /// Called when the user swipes to [index].
  void pageChanged(int index) {
    if (state.status != OnboardingStatus.ready) return;
    if (index < 0 || index >= state.slides.length) return;
    if (index == state.currentIndex) return;
    emit(state.copyWith(currentIndex: index));
  }

  /// Advances to the next slide, or completes onboarding on the last one.
  Future<void> next() async {
    if (state.status != OnboardingStatus.ready) return;
    if (state.isLastPage) return _complete();
    emit(state.copyWith(currentIndex: state.currentIndex + 1));
  }

  Future<void> skip() async {
    if (state.status != OnboardingStatus.ready) return;
    await _complete();
  }

  Future<void> _complete() async {
    emit(state.copyWith(status: OnboardingStatus.completing));
    try {
      await _repository.completeOnboarding();
    } catch (_) {
      // Failing to save the flag must not trap the user in onboarding; they
      // may simply see it again on next launch.
    }
    emit(state.copyWith(status: OnboardingStatus.completed));
  }

  void _emitFailure(String message) => emit(
    state.copyWith(status: OnboardingStatus.failure, errorMessage: message),
  );
}
