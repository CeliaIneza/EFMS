import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_controller.dart';

class ShellScreen extends ConsumerWidget {
  final Widget child;
  const ShellScreen({super.key, required this.child});

  int _indexForLocation(String location, bool isAdmin) {
    if (isAdmin) {
      if (location.startsWith('/dashboard')) return 0;
      if (location.startsWith('/documents')) return 1;
      if (location.startsWith('/users')) return 2;
      if (location.startsWith('/departments')) return 3;
      if (location.startsWith('/logs')) return 4;
      if (location.startsWith('/notifications')) return 5;
      if (location.startsWith('/settings')) return 6;
      return 0;
    } else {
      if (location.startsWith('/dashboard')) return 0;
      if (location.startsWith('/documents')) return 1;
      if (location.startsWith('/notifications')) return 2;
      if (location.startsWith('/settings')) return 3;
      return 0;
    }
  }

  void _onTap(BuildContext context, int index, bool isAdmin) {
    if (isAdmin) {
      switch (index) {
        case 0:
          context.go('/dashboard');
          return;
        case 1:
          context.go('/documents');
          return;
        case 2:
          context.go('/users');
          return;
        case 3:
          context.go('/departments');
          return;
        case 4:
          context.go('/logs');
          return;
        case 5:
          context.go('/notifications');
          return;
        case 6:
          context.go('/settings');
          return;
      }
    } else {
      switch (index) {
        case 0:
          context.go('/dashboard');
          return;
        case 1:
          context.go('/documents');
          return;
        case 2:
          context.go('/notifications');
          return;
        case 3:
          context.go('/settings');
          return;
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final authState = ref.watch(authControllerProvider);
    final isAdmin = authState.user?.isAdmin ?? false;
    final index = _indexForLocation(location, isAdmin);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => _onTap(context, i, isAdmin),
        destinations: isAdmin
            ? const [
                NavigationDestination(
                    icon: Icon(Icons.dashboard), label: 'Dashboard'),
                NavigationDestination(
                    icon: Icon(Icons.folder_open), label: 'Documents'),
                NavigationDestination(icon: Icon(Icons.people), label: 'Users'),
                NavigationDestination(
                    icon: Icon(Icons.business), label: 'Departments'),
                NavigationDestination(icon: Icon(Icons.history), label: 'Logs'),
                NavigationDestination(
                    icon: Icon(Icons.notifications), label: 'Notifications'),
                NavigationDestination(
                    icon: Icon(Icons.settings), label: 'Settings'),
              ]
            : const [
                NavigationDestination(
                    icon: Icon(Icons.dashboard), label: 'Dashboard'),
                NavigationDestination(
                    icon: Icon(Icons.folder_open), label: 'Documents'),
                NavigationDestination(
                    icon: Icon(Icons.notifications), label: 'Notifications'),
                NavigationDestination(
                    icon: Icon(Icons.settings), label: 'Settings'),
              ],
      ),
    );
  }
}
