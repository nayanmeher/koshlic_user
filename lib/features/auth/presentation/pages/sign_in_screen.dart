import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/sign_in_cubit.dart';

/// Email sign-in: enter an email, then the one-time code sent to it.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    return BlocConsumer<SignInCubit, SignInState>(
      listenWhen: (previous, current) =>
          previous.status != current.status || current.codeResent,
      listener: (context, state) {
        if (state.status == SignInStatus.signedIn) {
          _close(context);
        } else if (state.codeResent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('We sent another email to ${state.email}.')),
          );
        } else if (state.status == SignInStatus.enterEmail) {
          _codeController.clear();
        }
      },
      builder: (context, state) {
        final cubit = context.read<SignInCubit>();
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => _close(context),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    AppSpacing.md,
                    gutter,
                    AppSpacing.xl,
                  ),
                  children: state.isCodeStep
                      ? _codeStep(context, state, cubit)
                      : _emailStep(state, cubit),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _emailStep(SignInState state, SignInCubit cubit) => [
    const SectionHeading(eyebrow: 'Sign in', title: 'Welcome to Koshalic'),
    const SizedBox(height: AppSpacing.sm),
    Text(
      "Enter your email and we'll send you a sign-in link. "
      'New here? This creates your account.',
      style: AppTypography.bodyMedium,
    ),
    const SizedBox(height: AppSpacing.lg),
    TextField(
      key: const Key('signIn.email'),
      controller: _emailController,
      enabled: !state.isBusy,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.send,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      decoration: InputDecoration(
        labelText: 'Email',
        errorText: state.errorMessage,
      ),
      onSubmitted: cubit.submitEmail,
    ),
    const SizedBox(height: AppSpacing.lg),
    AppButton.primary(
      label: 'Send sign-in email',
      isLoading: state.status == SignInStatus.sendingCode,
      onPressed: () => cubit.submitEmail(_emailController.text),
    ),
  ];

  List<Widget> _codeStep(
    BuildContext context,
    SignInState state,
    SignInCubit cubit,
  ) => [
    const SectionHeading(eyebrow: 'Sign in', title: 'Check your email'),
    const SizedBox(height: AppSpacing.sm),
    Text(
      'We sent an email to ${state.email}. Tap the sign-in link in it on '
      'this phone, or enter the code if the email shows one.',
      style: AppTypography.bodyMedium,
    ),
    const SizedBox(height: AppSpacing.lg),
    TextField(
      key: const Key('signIn.code'),
      controller: _codeController,
      enabled: !state.isBusy,
      autofocus: true,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      decoration: InputDecoration(
        labelText: 'Code',
        errorText: state.errorMessage,
      ),
      onSubmitted: cubit.submitCode,
    ),
    const SizedBox(height: AppSpacing.lg),
    AppButton.primary(
      label: 'Sign in',
      isLoading: state.status == SignInStatus.verifying,
      onPressed: () => cubit.submitCode(_codeController.text),
    ),
    const SizedBox(height: AppSpacing.sm),
    Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        AppButton.text(
          label: 'Send again',
          onPressed: state.isBusy ? null : cubit.resendCode,
        ),
        AppButton.text(
          label: 'Use another email',
          onPressed: state.isBusy ? null : cubit.changeEmail,
        ),
      ],
    ),
  ];
}
