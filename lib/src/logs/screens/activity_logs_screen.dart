import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../core/api_services.dart';
import '../activity_logs_controller.dart';
import '../models/activity_log.dart';

class ActivityLogsScreen extends ConsumerStatefulWidget {
  const ActivityLogsScreen({super.key});

  @override
  ConsumerState<ActivityLogsScreen> createState() => _ActivityLogsScreenState();
}

class _ActivityLogsScreenState extends ConsumerState<ActivityLogsScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(activityLogsControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }


  Future<void> _export() async {
    try {
      final csv = await ref.read(auditApiProvider).exportCsv();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/efms_audit_logs_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv');
      await file.writeAsString(csv);
      await Share.shareXFiles([XFile(file.path)], text: 'EFMS Audit Logs');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activityLogsControllerProvider);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => ref.read(activityLogsControllerProvider.notifier).setSearch(v),
                    decoration: const InputDecoration(
                      hintText: 'Search logs...',
                      prefixIcon: Icon(Icons.search),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _export,
                  icon: const Icon(Icons.download_rounded),
                  tooltip: 'Export CSV',
                  style: IconButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  _filterChip(null, 'All Actions', state.action),
                  _filterChip('UPLOAD', 'Uploads', state.action),
                  _filterChip('DOWNLOAD', 'Downloads', state.action),
                  _filterChip('VIEW', 'Views', state.action),
                  _filterChip('DELETE', 'Deletes', state.action),
                  _filterChip('LOGIN', 'Logins', state.action),
                  _filterChip('RESTORE', 'Restores', state.action),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: state.isLoading && state.items.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.error != null && state.items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 48),
                            const SizedBox(height: 8),
                            Text(state.error!),
                            FilledButton(
                                onPressed: () => ref.read(activityLogsControllerProvider.notifier).refresh(),
                                child: const Text('Retry')),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.read(activityLogsControllerProvider.notifier).refresh(),
                        child: ListView.separated(
                          controller: _scrollCtrl,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                          itemCount: state.items.length + (state.hasMore ? 1 : 1),
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            if (i == state.items.length) {
                              if (state.hasMore) {
                                return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
                              }
                              return state.items.isEmpty
                                  ? const SizedBox.shrink()
                                  : const Center(
                                      child: Padding(
                                          padding: EdgeInsets.all(24),
                                          child: Text('End of logs', style: TextStyle(color: brandSlateText, fontSize: 12))));
                            }
                            return _AuditLogTile(log: state.items[i]);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String? action, String label, String? currentAction) {
    final isSelected = currentAction == action;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text(label, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : null)),
        onSelected: (v) {
          ref.read(activityLogsControllerProvider.notifier).setAction(action);
        },
        selectedColor: Theme.of(context).colorScheme.primary,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }
}

class _AuditLogTile extends StatelessWidget {
  final ActivityLogEntry log;
  const _AuditLogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final action = (log.action ?? '').toString();
    final user = (log.userFullName ?? log.userEmail ?? 'System').toString();
    final timestamp = (log.timestamp ?? '').toString();
    final details = (log.details ?? '').toString();
    
    DateTime? dt;
    try { dt = DateTime.parse(timestamp); } catch(_) {}
    final timeStr = dt != null ? DateFormat('MMM d, HH:mm:ss').format(dt) : timestamp;

    IconData icon;
    Color color;
    switch (action.toUpperCase()) {
      case 'UPLOAD':
        icon = Icons.upload_file_rounded;
        color = Colors.blue;
        break;
      case 'DOWNLOAD':
        icon = Icons.downloading_rounded;
        color = Colors.green;
        break;
      case 'DELETE':
      case 'PERMANENT_DELETE':
        icon = Icons.delete_outline_rounded;
        color = Colors.red;
        break;
      case 'LOGIN':
        icon = Icons.login_rounded;
        color = Colors.purple;
        break;
      case 'LOGOUT':
        icon = Icons.logout_rounded;
        color = Colors.orange;
        break;
      case 'VIEW':
        icon = Icons.visibility_outlined;
        color = Colors.blueGrey;
        break;
      case 'EDIT':
      case 'UPDATE':
        icon = Icons.edit_note_rounded;
        color = Colors.amber;
        break;
      default:
        icon = Icons.info_outline_rounded;
        color = brandSlateText;
    }

    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(user, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(timeStr, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                Text(action.replaceAll('_', ' '), style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                if (details.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(details, style: Theme.of(context).textTheme.bodySmall),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
