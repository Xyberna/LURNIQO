import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/widgets/lurniqo_logo.dart';

/// Responsive navigation shell: bottom navigation on narrow layouts, a rail on
/// wide layouts.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.currentPath, required this.child});

  final String currentPath;
  final Widget child;

  static const _destinations = <_Destination>[
    _Destination(
      path: AppRoutes.home,
      label: 'Discover',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore,
    ),
    _Destination(
      path: AppRoutes.catalogue,
      label: 'Catalogue',
      icon: Icons.library_books_outlined,
      selectedIcon: Icons.library_books,
    ),
    _Destination(
      path: AppRoutes.profile,
      label: 'Account',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  int get _selectedIndex {
    if (currentPath.startsWith(AppRoutes.profile)) return 2;
    if (currentPath.startsWith(AppRoutes.catalogue)) return 1;
    return 0;
  }

  void _go(BuildContext context, int index) {
    context.go(_destinations[index].path);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    if (!wide) {
      return Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => _go(context, index),
          destinations: [
            for (final destination in _destinations)
              NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.selectedIcon),
                label: destination.label,
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) => _go(context, index),
            labelType: NavigationRailLabelType.all,
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: LurniqoLogo(size: 40),
            ),
            destinations: [
              for (final destination in _destinations)
                NavigationRailDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: Text(destination.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination({
    required this.path,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
