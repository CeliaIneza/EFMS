import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_controller.dart';
import '../core/api_services.dart';
import '../core/theme_controller.dart';
import '../documents/screens/documents_screen.dart';
import '../users/screens/users_screen.dart';

class ShellScreen extends ConsumerWidget {
  final Widget child;
  const ShellScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final isAdmin = user?.isAdmin ?? false;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final location = GoRouterState.of(context).uri.toString();

    return Scaffold(
      appBar: _buildAppBar(context, ref, location, isDark),
      drawer: _buildDrawer(context, ref, isAdmin, user, location, isDark),
      body: child,
      floatingActionButton: _buildFAB(context, location),
    );
  }

  Widget? _buildFAB(BuildContext context, String location) {
    if (location.startsWith('/documents')) {
      return const DocumentsFloatingButton();
    }
    if (location.startsWith('/users')) {
      return const InviteUserButton();
    }
    return null;
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, WidgetRef ref, String location, bool isDark) {
    final auth = ref.watch(authControllerProvider);
    final isAdmin = auth.user?.isAdmin ?? false;
    final title = _titleForLocation(location, isAdmin);

    return AppBar(
      title: Text(title),
      actions: [
        // Notification bell
        _NotificationBell(),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context, WidgetRef ref, bool isAdmin, dynamic user, String location, bool isDark) {
    final colorScheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Header: Logo + Close
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
              child: Row(
                children: [
                  Image.asset(
                    isDark ? 'assets/images/intouch-logo-white.png' : 'assets/images/intouch-logo.png',
                    height: 36,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 24),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Navigation items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: _buildNavItems(context, isAdmin, location, colorScheme),
              ),
            ),
            const Divider(height: 1),
            // Footer: User Profile + Logout/Theme
            _DrawerFooter(ref: ref, isDark: isDark, user: user),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildNavItems(BuildContext context, bool isAdmin, String location, ColorScheme cs) {
    final items = <_NavItem>[
      _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard', path: '/dashboard'),
      _NavItem(icon: Icons.folder_open_rounded, label: 'Files', path: '/documents'),
      _NavItem(icon: Icons.archive_rounded, label: 'Archive', path: '/archive'),
      if (isAdmin) _NavItem(icon: Icons.people_alt_rounded, label: 'Users', path: '/users'),
      if (isAdmin) _NavItem(icon: Icons.business_rounded, label: 'Departments', path: '/departments'),
      if (isAdmin) _NavItem(icon: Icons.assignment_rounded, label: 'Audit Logs', path: '/logs'),
      _NavItem(icon: Icons.notifications_rounded, label: 'Notifications', path: '/notifications'),
      _NavItem(icon: Icons.settings_rounded, label: 'Settings', path: '/settings'),
    ];

    return items.map((item) {
      final isSelected = location.startsWith(item.path);
      final selectedColor = cs.primary;
      return ListTile(
        leading: Icon(item.icon, size: 22, color: isSelected ? selectedColor : null),
        title: Text(
          item.label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? selectedColor : null,
          ),
        ),
        selected: isSelected,
        selectedTileColor: selectedColor.withOpacity(0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        onTap: () {
          Navigator.of(context).pop();
          context.go(item.path);
        },
      );
    }).toList();
  }

  String _titleForLocation(String location, bool isAdmin) {
    if (location.startsWith('/dashboard')) return 'Dashboard';
    if (location.startsWith('/documents')) return 'Files';
    if (location.startsWith('/archive')) return 'Archive';
    if (location.startsWith('/users')) return 'User Management';
    if (location.startsWith('/departments')) return 'Departments';
    if (location.startsWith('/logs')) return 'Audit Logs';
    if (location.startsWith('/notifications')) return 'Notifications';
    if (location.startsWith('/settings')) return 'Settings';
    return 'EFMS';
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String path;
  const _NavItem({required this.icon, required this.label, required this.path});
}

// Drawer Footer contains User Profile + Theme Toggle + Logout

class _DrawerFooter extends StatelessWidget {
  final WidgetRef ref;
  final bool isDark;
  final dynamic user;
  const _DrawerFooter({required this.ref, required this.isDark, required this.user});

  @override
  Widget build(BuildContext context) {
    final name = user?.fullName ?? 'EFMS User';
    final email = user?.email ?? '';
    final initials = name.isNotEmpty ? name.split(' ').map((e) => e.isEmpty ? '' : e[0]).take(2).join().toUpperCase() : 'U';
    final isAdmin = user?.isAdmin ?? false;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // User Profile Section
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(email, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: isAdmin ? Colors.blue.withOpacity(0.12) : Colors.green.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        (user?.roleName ?? 'staff').toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: isAdmin ? Colors.blue : Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Theme toggle
              Expanded(
                child: InkWell(
                  onTap: () => ref.read(themeControllerProvider.notifier).toggle(),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(isDark ? 'Light Mode' : 'Dark Mode', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ),
              // Logout
              IconButton(
                onPressed: () async {
              Navigator.of(context).pop();
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await ref.read(authControllerProvider.notifier).logout();
              }
            },
            icon: const Icon(Icons.logout_rounded, color: Colors.red),
            tooltip: 'Logout',
          ),
        ],
      ),
    ),
      ],
    );
  }
}

class _NotificationBell extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<int>(
      future: ref.read(notificationsApiProvider).getUnreadCount(),
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () => GoRouter.of(context).go('/notifications'),
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
            ),
            if (count > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(color: Color(0xFFEF4444), shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      count > 9 ? '9+' : count.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
