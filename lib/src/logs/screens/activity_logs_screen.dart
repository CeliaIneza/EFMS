import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/auth_controller.dart';
import '../../auth/models/user_profile.dart';
import '../../common/async_value_view.dart';
import '../../common/date_fmt.dart';
import '../logs_controller.dart';

class ActivityLogsScreen extends ConsumerWidget {
  const ActivityLogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final isAdmin = auth.user?.role == UserRole.admin;

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Activity logs')),
        body: const Center(child: Text('Access restricted (admin only).')),
      );
    }

    final logs = ref.watch(activityLogsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity logs'),
        actions: [
          IconButton(
            onPressed: () => ref.refresh(activityLogsProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncValueView(
        value: logs,
        onRetry: () => ref.refresh(activityLogsProvider),
        builder: (items) {
          if (items.isEmpty) return const Center(child: Text('No logs.'));
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final l = items[i];
              return ListTile(
                leading: const Icon(Icons.event_note),
                title: Text('${l.user} • ${l.action}'),
                subtitle: Text('${fmtDate(l.timestamp)} • ${l.targetFile ?? '-'}'),
              );
            },
          );
        },
      ),
    );
  }
}

