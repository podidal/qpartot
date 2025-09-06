import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/routing/app_routes.dart';

class MainAppShell extends StatefulWidget {
  final Widget child;

  const MainAppShell({super.key, required this.child});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _selectedIndex = 0;

  final List<NavigationDestination> _destinations = [
    const NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    const NavigationDestination(
      icon: Icon(Icons.library_music_outlined),
      selectedIcon: Icon(Icons.library_music),
      label: 'Library',
    ),
    const NavigationDestination(
      icon: Icon(Icons.mic_outlined),
      selectedIcon: Icon(Icons.mic),
      label: 'Record',
    ),
    const NavigationDestination(
      icon: Icon(Icons.play_arrow_outlined),
      selectedIcon: Icon(Icons.play_arrow),
      label: 'Training',
    ),
    const NavigationDestination(
      icon: Icon(Icons.analytics_outlined),
      selectedIcon: Icon(Icons.analytics),
      label: 'Stats',
    ),
  ];

  final List<String> _routes = [
    AppRoutes.home,
    AppRoutes.library,
    AppRoutes.record,
    AppRoutes.training,
    AppRoutes.statistics,
  ];

  void _onDestinationSelected(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });
      context.go(_routes[index]);
    }
  }

  void _updateSelectedIndex(String location) {
    final routeIndex = _routes.indexWhere((route) => location.startsWith(route));
    if (routeIndex != -1 && routeIndex != _selectedIndex) {
      setState(() {
        _selectedIndex = routeIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Update selected index based on current route
    final location = GoRouterState.of(context).uri.path;
    _updateSelectedIndex(location);

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: _destinations,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.1),
        elevation: 8,
      ),
      floatingActionButton: _shouldShowFAB(location) 
          ? FloatingActionButton(
              onPressed: () => context.go(AppRoutes.settings),
              child: const Icon(Icons.settings),
            )
          : null,
    );
  }

  bool _shouldShowFAB(String location) {
    // Show FAB on home screen
    return location == AppRoutes.home;
  }
}