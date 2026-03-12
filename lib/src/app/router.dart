import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_controller.dart';
import '../auth/screens/change_password_screen.dart';
import '../auth/screens/forgot_password_screen.dart';
import '../dashboard/screens/admin_dashboard_screen.dart';
import '../dashboard/screens/staff_dashboard_screen.dart';
import '../departments/screens/departments_screen.dart';
import '../documents/screens/document_detail_screen.dart';
import '../documents/screens/documents_screen.dart';
import '../logs/screens/activity_logs_screen.dart';
import '../notifications/screens/notifications_screen.dart';
import '../settings/screens/settings_screen.dart';
import '../shell/shell_screen.dart';
import '../auth/screens/login_screen.dart';
import '../users/screens/users_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/documents',
    refreshListenable: RouterRefreshNotifier(ref),
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final isLoggingIn = state.matchedLocation == '/login';

      if (auth.isLoading) return isLoggingIn ? null : '/login';
      if (!auth.isAuthed) return isLoggingIn ? null : '/login';
      if (isLoggingIn) {
        // Redirect based on user role
        final user = auth.user;
        if (user?.isAdmin == true) {
          return '/dashboard';
        } else {
          return '/dashboard';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) {
              final auth = ref.read(authControllerProvider);
              final isAdmin = auth.user?.isAdmin ?? false;
              return isAdmin
                  ? const AdminDashboardScreen()
                  : const StaffDashboardScreen();
            },
          ),
          GoRoute(
            path: '/documents',
            builder: (context, state) => const DocumentsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return DocumentDetailScreen(documentId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UsersScreen(),
          ),
          GoRoute(
            path: '/departments',
            builder: (context, state) => const DepartmentsScreen(),
          ),
          GoRoute(
            path: '/logs',
            builder: (context, state) => const ActivityLogsScreen(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});

class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(this.ref) {
    ref.listen<AuthState>(authControllerProvider, (_, __) => notifyListeners());
  }

  final Ref ref;
}
