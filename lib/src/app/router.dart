import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_controller.dart';
import '../auth/screens/change_password_screen.dart';
import '../auth/screens/forgot_password_screen.dart';
import '../auth/screens/login_screen.dart';
import '../auth/screens/setup_password_screen.dart';
import '../dashboard/screens/admin_dashboard_screen.dart';
import '../dashboard/screens/staff_dashboard_screen.dart';
import '../departments/screens/departments_screen.dart';
import '../documents/screens/archive_screen.dart';
import '../documents/screens/document_detail_screen.dart';
import '../documents/screens/documents_screen.dart';
import '../documents/screens/photo_viewer_screen.dart';
import '../logs/screens/activity_logs_screen.dart';
import '../notifications/screens/notifications_screen.dart';
import '../settings/screens/settings_screen.dart';
import '../shell/shell_screen.dart';
import '../users/screens/users_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: RouterRefreshNotifier(ref),
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      final publicRoutes = ['/login', '/forgot-password', '/setup-password'];
      final isPublic = publicRoutes.any((r) => loc.startsWith(r));

      if (auth.isLoading) return null;
      if (!auth.isAuthed) return isPublic ? null : '/login';
      if (isPublic) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/setup-password', builder: (ctx, state) {
        final uid = state.uri.queryParameters['uid'] ?? '';
        final token = state.uri.queryParameters['token'] ?? '';
        return SetupPasswordScreen(uid: uid, token: token);
      }),
      GoRoute(path: '/change-password', builder: (_, __) => const ChangePasswordScreen()),
      ShellRoute(
        builder: (context, state, child) => ShellScreen(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (ctx, state) {
              final auth = ref.read(authControllerProvider);
              return auth.user?.isAdmin == true
                  ? const AdminDashboardScreen()
                  : const StaffDashboardScreen();
            },
          ),
          GoRoute(
            path: '/documents',
            builder: (_, __) => const DocumentsScreen(),
            routes: [
              GoRoute(path: ':id', builder: (ctx, state) => DocumentDetailScreen(documentId: state.pathParameters['id']!)),
              GoRoute(
                path: 'viewer',
                builder: (ctx, state) {
                  final url = state.uri.queryParameters['url'] ?? '';
                  final title = state.uri.queryParameters['title'] ?? 'Document';
                  return PhotoViewerScreen(imageUrl: url, title: title);
                },
              ),
            ],
          ),
          GoRoute(path: '/archive', builder: (_, __) => const ArchiveScreen()),
          GoRoute(path: '/users', builder: (_, __) => const UsersScreen()),
          GoRoute(path: '/departments', builder: (_, __) => const DepartmentsScreen()),
          GoRoute(path: '/logs', builder: (_, __) => const ActivityLogsScreen()),
          GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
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
