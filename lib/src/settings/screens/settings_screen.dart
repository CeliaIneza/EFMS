import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_controller.dart';
import '../../core/config.dart';
import '../../core/theme_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final themeState = ref.watch(themeControllerProvider);
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Account',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Name: ${user?.displayName ?? '-'}'),
                  Text('Email: ${user?.email ?? '-'}'),
                  Text('Department: ${user?.department ?? '-'}'),
                  Text('Role: ${user?.role.name ?? '-'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette),
                  title: const Text('Theme'),
                  subtitle:
                      Text(_getThemeDescription(themeState.themeModeOption)),
                  trailing: DropdownButton<ThemeModeOption>(
                    value: themeState.themeModeOption,
                    items: const [
                      DropdownMenuItem(
                        value: ThemeModeOption.system,
                        child: Text('System'),
                      ),
                      DropdownMenuItem(
                        value: ThemeModeOption.light,
                        child: Text('Light'),
                      ),
                      DropdownMenuItem(
                        value: ThemeModeOption.dark,
                        child: Text('Dark'),
                      ),
                    ],
                    onChanged: (option) {
                      if (option != null) {
                        ref
                            .read(themeControllerProvider.notifier)
                            .setThemeMode(option);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: const Text('Backend base URL'),
              subtitle: Text(AppConfig.baseUrl),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_reset),
              title: const Text('Change password'),
              subtitle: const Text('Update your sign-in password'),
              onTap: () => context.go('/change-password'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  String _getThemeDescription(ThemeModeOption option) {
    switch (option) {
      case ThemeModeOption.system:
        return 'Follow system settings';
      case ThemeModeOption.light:
        return 'Always use light theme';
      case ThemeModeOption.dark:
        return 'Always use dark theme';
    }
  }
}
