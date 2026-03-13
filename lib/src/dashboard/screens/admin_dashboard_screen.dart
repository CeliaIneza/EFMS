import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../auth/auth_controller.dart';
import '../../core/api_services.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<Map<String, dynamic>>(
      future: ref.read(dashboardApiProvider).getDashboardStats(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 8),
              Text('Error: ${snap.error}'),
              TextButton(onPressed: () => (context as Element).markNeedsBuild(), child: const Text('Retry'))
            ],
          ));
        }
        final data = snap.data ?? {};
        return _AdminDashboardBody(data: data);
      },
    );
  }
}

class _AdminDashboardBody extends ConsumerWidget {
  final Map<String, dynamic> data;
  const _AdminDashboardBody({required this.data});

  String _formatBytes(dynamic bytes) {
    final b = (bytes as num?)?.toInt() ?? 0;
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)} KB';
    if (b < 1024 * 1024 * 1024) return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(b / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final totalDocs = data['total_accessible_documents'] ?? 0;
    final totalUsers = data['total_users'] ?? 0;
    final totalDepts = data['total_departments'] ?? 0;
    final storageBytes = data['total_storage_bytes'] ?? 0;
    final byCategory = (data['by_category'] as List?) ?? [];
    final recentUploads = (data['recent_uploads'] as List?) ?? [];

    return RefreshIndicator(
      onRefresh: () async => ref.read(authControllerProvider.notifier).refreshProfile(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Welcome Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back,', style: Theme.of(context).textTheme.titleSmall),
              Text(user?.firstName ?? 'Administrator', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(DateFormat('EEEE, MMMM d').format(DateTime.now()), style: Theme.of(context).textTheme.bodySmall),
            ],
          ),

          const SizedBox(height: 24),

          // High-level Stats Grid
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              StatCard(label: 'Documents', value: totalDocs.toString(), icon: Icons.folder_copy_rounded, color: const Color(0xFF6366F1)),
              StatCard(label: 'Total Users', value: totalUsers.toString(), icon: Icons.group_rounded, color: const Color(0xFF8B5CF6)),
              StatCard(label: 'Departments', value: totalDepts.toString(), icon: Icons.workspaces_rounded, color: const Color(0xFF10B981)),
              StatCard(label: 'Storage', value: _formatBytes(storageBytes), icon: Icons.cloud_done_rounded, color: const Color(0xFFF59E0B)),
            ],
          ),

          const SizedBox(height: 32),

          // Storage Usage Gauge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Storage Management', style: Theme.of(context).textTheme.titleLarge),
              Text(storageBytes > 0 ? 'Active' : 'Empty', style: TextStyle(color: brandSlateText, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Plan Capacity', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(_formatBytes(storageBytes), style: const TextStyle(color: brandWhite, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (storageBytes / (100 * 1024 * 1024 * 1024)).clamp(0, 1), // Assume 100GB plan for visual
                    minHeight: 12,
                    backgroundColor: brandSlate700.withOpacity(0.5),
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0 GB', style: TextStyle(fontSize: 10, color: brandSlateText)),
                    Text('100 GB Plan', style: TextStyle(fontSize: 10, color: brandSlateText)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Analytics Section
          if (byCategory.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Category Distribution', style: Theme.of(context).textTheme.titleLarge),
                const Icon(Icons.analytics_outlined, size: 20, color: Color(0xFF94A3B8)),
              ],
            ),
            const SizedBox(height: 16),
            GlassCard(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: (byCategory.map((e) => (e['count'] as num).toDouble()).reduce((a, b) => a > b ? a : b) * 1.3),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, meta) {
                            final idx = v.toInt();
                            if (idx < 0 || idx >= byCategory.length) return const SizedBox.shrink();
                            final label = ((byCategory[idx]['label'] ?? byCategory[idx]['category']) as String);
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(label.length > 6 ? label.substring(0, 5) + '..' : label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                            );
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    barGroups: byCategory.asMap().entries.map((e) {
                      final colors = [const Color(0xFF6366F1), const Color(0xFF8B5CF6), const Color(0xFF10B981), const Color(0xFFF59E0B)];
                      final color = colors[e.key % colors.length];
                      return BarChartGroupData(
                        x: e.key,
                        barRods: [
                          BarChartRodData(
                            toY: (e.value['count'] as num).toDouble(),
                            color: color,
                            width: 22,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: (byCategory.map((e) => (e['count'] as num).toDouble()).reduce((a, b) => a > b ? a : b) * 1.3),
                              color: color.withOpacity(0.08),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Recent Activity Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge),
              TextButton(onPressed: () {}, child: const Text('View All', style: TextStyle(fontSize: 13))),
            ],
          ),
          const SizedBox(height: 12),
          if (recentUploads.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No recent activity', style: TextStyle(color: brandSlateText, fontSize: 12))),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentUploads.take(5).length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) => _RecentDocTile(doc: recentUploads[i] as Map<String, dynamic>),
            ),
        ],
      ),
    );
  }
}

class _RecentDocTile extends StatelessWidget {
  final Map<String, dynamic> doc;
  const _RecentDocTile({required this.doc});

  @override
  Widget build(BuildContext context) {
    final fileType = (doc['file_type'] ?? '').toString();
    final fileName = (doc['file_name'] ?? '').toString();
    final dept = (doc['department_owner'] as Map?)?['display_name'] ?? '';
    final date = doc['upload_date']?.toString() ?? '';
    String formattedDate = '';
    try {
      formattedDate = DateFormat('MMM d, yyyy').format(DateTime.parse(date));
    } catch (_) {}

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          FileTypeIcon(fileType: fileType, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fileName, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('$dept • $formattedDate', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: const Color(0xFF3B82F6).withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
            child: Text(fileType.toUpperCase(), style: const TextStyle(color: Color(0xFF3B82F6), fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
