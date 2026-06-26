import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_strings.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _paths = ['/home', '/schedule', '/events', '/consultations', '/map', '/profile'];
  static const _icons = [
    Icons.home_outlined, Icons.calendar_today_outlined, Icons.campaign_outlined,
    Icons.school_outlined, Icons.map_outlined, Icons.person_outline,
  ];
  static const _activeIcons = [
    Icons.home, Icons.calendar_today, Icons.campaign,
    Icons.school, Icons.map, Icons.person,
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final idx = _paths.indexWhere((p) => location.startsWith(p));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final labels = [
      s.navHome, s.navSchedule, s.navEvents,
      s.navConsultations, s.navMap, s.navProfile,
    ];
    final currentIndex = _currentIndex(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          if (index != currentIndex) context.go(_paths[index]);
        },
        destinations: List.generate(
          _paths.length,
          (i) => NavigationDestination(
            icon: Icon(_icons[i]),
            selectedIcon: Icon(_activeIcons[i]),
            label: labels[i],
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 8,
      ),
    );
  }
}
