import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/onboarding_page_indicator.dart';
import '../widgets/onboarding_slide_view.dart';

/// Hosts the onboarding pager. Expects an [OnboardingCubit] above it.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == OnboardingStatus.completed,
      listener: (context, _) => context.go(AppRoutes.home),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<OnboardingCubit, OnboardingState>(
            buildWhen: (previous, current) =>
                previous.status != current.status ||
                previous.slides != current.slides,
            builder: (context, state) => switch (state.status) {
              OnboardingStatus.loading => const AppLoadingView(),
              OnboardingStatus.failure => AppErrorView(
                message: state.errorMessage ?? 'Unable to load onboarding.',
                onRetry: context.read<OnboardingCubit>().loadSlides,
              ),
              OnboardingStatus.ready ||
              OnboardingStatus.completing ||
              OnboardingStatus.completed => const _OnboardingPager(),
            },
          ),
        ),
      ),
    );
  }
}

class _OnboardingPager extends StatefulWidget {
  const _OnboardingPager();

  @override
  State<_OnboardingPager> createState() => _OnboardingPagerState();
}

class _OnboardingPagerState extends State<_OnboardingPager> {
  late final PageController _controller = PageController(
    initialPage: context.read<OnboardingCubit>().state.currentIndex,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncPage(BuildContext context, OnboardingState state) {
    if (!_controller.hasClients) return;
    if (_controller.page?.round() == state.currentIndex) return;
    _controller.animateToPage(
      state.currentIndex,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    final slides = cubit.state.slides;

    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) =>
          previous.currentIndex != current.currentIndex,
      listener: _syncPage,
      child: Column(
        children: [
          const _OnboardingTopBar(),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: slides.length,
              onPageChanged: cubit.pageChanged,
              itemBuilder: (context, index) => OnboardingSlideView(
                slide: slides[index],
                pageNumber: index + 1,
                pageCount: slides.length,
              ),
            ),
          ),
          const _OnboardingControls(),
        ],
      ),
    );
  }
}

class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar();

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.sm, gutter - 8, 0),
      child: Row(
        children: [
          const BrandWordmark(showTagline: false, scale: 0.6),
          const Spacer(),
          BlocBuilder<OnboardingCubit, OnboardingState>(
            buildWhen: (p, c) =>
                p.isLastPage != c.isLastPage || p.status != c.status,
            builder: (context, state) {
              final visible =
                  !state.isLastPage && state.status == OnboardingStatus.ready;
              return AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: IgnorePointer(
                  ignoring: !visible,
                  child: AppButton.text(
                    label: 'Skip',
                    onPressed: context.read<OnboardingCubit>().skip,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OnboardingControls extends StatelessWidget {
  const _OnboardingControls();

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        AppSpacing.lg,
        gutter,
        AppSpacing.md,
      ),
      child: BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (context, state) => ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Column(
            children: [
              OnboardingPageIndicator(
                count: state.slides.length,
                currentIndex: state.currentIndex,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton.primary(
                key: const ValueKey('onboarding-primary-button'),
                label: state.isLastPage ? 'Get Started' : 'Continue',
                icon: state.isLastPage ? null : Icons.arrow_forward_rounded,
                isLoading: state.status == OnboardingStatus.completing,
                onPressed: context.read<OnboardingCubit>().next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
