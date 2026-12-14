import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/theme/theme.dart';
import 'package:koshilc_user/core/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('AppTheme', () {
    test('uses the brand palette and fonts', () {
      final theme = AppTheme.light;
      expect(theme.colorScheme.primary, AppColors.maroon);
      expect(theme.colorScheme.secondary, AppColors.gold);
      expect(theme.scaffoldBackgroundColor, AppColors.ivory);
      expect(theme.textTheme.displayLarge?.fontFamily, 'PlayfairDisplay');
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Inter');
    });

    test('configures buttons, inputs and bottom navigation', () {
      final theme = AppTheme.light;
      expect(
        theme.elevatedButtonTheme.style?.backgroundColor?.resolve({}),
        AppColors.maroon,
      );
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(
        theme.inputDecorationTheme.focusedBorder,
        isA<OutlineInputBorder>(),
      );
      expect(
        theme.bottomNavigationBarTheme.selectedItemColor,
        AppColors.maroon,
      );
      expect(
        theme.bottomNavigationBarTheme.unselectedItemColor,
        AppColors.textMuted,
      );
    });
  });

  group('AppButton', () {
    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(AppButton.primary(label: 'Continue', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Continue'));
      expect(taps, 1);
    });

    testWidgets('shows a loader and ignores taps while loading', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          AppButton.primary(
            label: 'Continue',
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.text('Continue'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(taps, 0);
    });
  });

  group('ProductImage', () {
    testWidgets('shows a labelled placeholder when no source is given', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 200,
            child: ProductImage(placeholderLabel: 'saree_hero.jpg'),
          ),
        ),
      );
      expect(find.byType(ImagePlaceholder), findsOneWidget);
      expect(find.text('saree_hero.jpg'), findsOneWidget);
    });

    testWidgets('falls back to the placeholder when an asset is missing', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 200,
            child: ProductImage(
              placeholderLabel: 'missing.jpg',
              assetPath: 'assets/images/missing.jpg',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ImagePlaceholder), findsOneWidget);
    });
  });

  group('AppErrorView', () {
    testWidgets('shows the message and triggers retry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        _wrap(AppErrorView(message: 'Offline', onRetry: () => retries++)),
      );
      expect(find.text('Offline'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });
  });

  group('SectionHeading', () {
    testWidgets('renders eyebrow in uppercase and the action', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          SectionHeading(
            eyebrow: 'New in',
            title: 'Sambalpuri Sarees',
            actionLabel: 'View all',
            onAction: () => tapped = true,
          ),
        ),
      );
      expect(find.text('NEW IN'), findsOneWidget);
      expect(find.text('Sambalpuri Sarees'), findsOneWidget);
      await tester.tap(find.text('View all'));
      expect(tapped, isTrue);
    });
  });
}
