import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

/// Hosts the five main tabs and Koshalic's custom bottom navigation.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) => navigationShell.goBranch(
    index,
    // Re-tapping the active tab returns to that tab's root.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _KoshalicNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTap,
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _KoshalicNavBar extends StatelessWidget {
  const _KoshalicNavBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItem> _items = [
    _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
    _NavItem('Explore', Icons.explore_outlined, Icons.explore_rounded),
    _NavItem('Wishlist', Icons.favorite_border_rounded, Icons.favorite_rounded),
    _NavItem('Bag', Icons.shopping_bag_outlined, Icons.shopping_bag_rounded),
    _NavItem('Profile', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = BottomNavigationBarTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.backgroundColor ?? AppColors.ivory,
        border: const Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: _items[i],
                    selected: i == currentIndex,
                    theme: theme,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final BottomNavigationBarThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        (selected ? theme.selectedItemColor : theme.unselectedItemColor) ??
        AppColors.textMuted;
    final labelStyle =
        (selected ? theme.selectedLabelStyle : theme.unselectedLabelStyle) ??
        AppTypography.labelMedium;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        highlightColor: const Color(0x00000000),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? item.activeIcon : item.icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              item.label,
              maxLines: 1,
              style: labelStyle.copyWith(color: color),
            ),
            const SizedBox(height: 3),
            // Small gold diamond marks the active tab.
            AnimatedOpacity(
              opacity: selected ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: Transform.rotate(
                angle: 0.785398,
                child: const SizedBox.square(
                  dimension: 4,
                  child: ColoredBox(color: AppColors.gold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
