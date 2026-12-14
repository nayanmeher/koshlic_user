part of 'onboarding_cubit.dart';

enum OnboardingStatus { loading, ready, completing, completed, failure }

final class OnboardingState extends Equatable {
  const OnboardingState({
    this.status = OnboardingStatus.loading,
    this.slides = const [],
    this.currentIndex = 0,
    this.errorMessage,
  });

  final OnboardingStatus status;
  final List<OnboardingSlide> slides;
  final int currentIndex;
  final String? errorMessage;

  bool get isLastPage => slides.isNotEmpty && currentIndex == slides.length - 1;

  OnboardingState copyWith({
    OnboardingStatus? status,
    List<OnboardingSlide>? slides,
    int? currentIndex,
    String? errorMessage,
  }) => OnboardingState(
    status: status ?? this.status,
    slides: slides ?? this.slides,
    currentIndex: currentIndex ?? this.currentIndex,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, slides, currentIndex, errorMessage];
}
