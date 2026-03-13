import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../auth/auth_controller.dart';
import '../../core/api_services.dart';

class StaffDashboardScreen extends ConsumerWidget {
  const StaffDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<Map<String, dynamic>>(
      future: ref.read(dashboardApiProvider).getDashboardStats(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('Error: ${snap.error}'));
        }
        final data = snap.data ?? {};
        return _StaffDashboardBody(data: data);
      },
    );
  }
}

class _StaffDashboardBody extends ConsumerWidget {
  final Map<String, dynamic> data;
  const _StaffDashboardBody({required this.data});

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
    final storageBytes = data['total_storage_bytes'] ?? 0;
    final byCategory = (data['by_category'] as List?) ?? [];
    final recentUploads = (data['recent_uploads'] as List?) ?? [];
    final recentlyViewed = (data['recently_viewed'] as List?) ?? [];

    return RefreshIndicator(
      onRefresh: () async => ref.read(authControllerProvider.notifier).refreshProfile(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back,', style: Theme.of(context).textTheme.titleSmall),
              Text(user?.firstName ?? 'Employee', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 4),
              Text(DateFormat('EEEE, MMM d').format(DateTime.now()), style: Theme.of(context).textTheme.bodySmall),
            ],
          ),

          const SizedBox(height: 24),

          // Stats
          Row(
            children: [
              Expanded(child: StatCard(label: 'My Documents', value: totalDocs.toString(), icon: Icons.snippet_folder_rounded, color: const Color(0xFF6366F1))),
              const SizedBox(width: 16),
              Expanded(child: StatCard(label: 'Storage Used', value: _formatBytes(storageBytes), icon: Icons.cloud_circle_rounded, color: const Color(0xFF8B5CF6))),
            ],
          ),

          const SizedBox(height: 32),

          // My Storage Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('My Storage', style: Theme.of(context).textTheme.titleLarge),
              Text(_formatBytes(storageBytes), style: const TextStyle(color: brandSlateText, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Usage based on your uploads', style: TextStyle(fontSize: 12, color: brandSlateText)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (storageBytes / (5 * 1024 * 1024 * 1024)).clamp(0, 1), // 5GB personal limit visualization
                    minHeight: 8,
                    backgroundColor: brandSlate700.withOpacity(0.5),
                    color: const Color(0xFF8B5CF6),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatBytes(storageBytes), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    const Text('5.0 GB Quota', style: TextStyle(fontSize: 10, color: brandSlateText)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // By Category Progress
          if (byCategory.isNotEmpty) ...[
            Text('Documents by Category', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                children: byCategory.take(5).map((cat) {
                  final label = (cat['label'] ?? cat['category'] ?? '').toString();
                  final count = (cat['count'] as num?)?.toInt() ?? 0;
                  final total = byCategory.fold<int>(0, (s, e) => s + ((e['count'] as num?)?.toInt() ?? 0));
                  final pct = total > 0 ? count / total : 0.0;
                  final colors = [const Color(0xFF6366F1), const Color(0xFF8B5CF6), const Color(0xFF10B981), const Color(0xFFF59E0B)];
                  final color = colors[byCategory.indexOf(cat) % colors.length];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(label.replaceAll('_', ' ').toCapitalized(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: pct.toDouble(),
                            backgroundColor: color.withOpacity(0.1),
                            color: color,
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Recently Viewed Horizontal
          if (recentlyViewed.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recently Viewed', style: Theme.of(context).textTheme.titleLarge),
                const Icon(Icons.history_rounded, size: 20, color: Color(0xFF94A3B8)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recentlyViewed.take(5).length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) => _RecentlyViewedCard(doc: recentlyViewed[i] as Map<String, dynamic>),
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Recent Uploads
          if (recentUploads.isNotEmpty) ...[
            Text('Latest Uploads', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ...recentUploads.take(5).map((doc) => _DocTile(doc: doc as Map<String, dynamic>)),
          ],
        ],
      ),
    );
  }
}

class _RecentlyViewedCard extends StatelessWidget {
  final Map<String, dynamic> doc;
  const _RecentlyViewedCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    final fileType = (doc['file_type'] ?? '').toString();
    final fileName = (doc['file_name'] ?? '').toString();
    return SizedBox(
      width: 150,
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FileTypeIcon(fileType: fileType, size: 32),
            const SizedBox(height: 10),
            Text(fileName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _DocTile extends StatelessWidget {
  final Map<String, dynamic> doc;
  const _DocTile({required this.doc});

  @override
  Widget build(BuildContext context) {
    final fileType = (doc['file_type'] ?? '').toString();
    final fileName = (doc['file_name'] ?? '').toString();
    final catDisplay = (doc['category_display'] ?? doc['category'] ?? '').toString();
    final date = doc['upload_date']?.toString() ?? '';
    String formattedDate = '';
    try { formattedDate = DateFormat('MMM d, HH:mm').format(DateTime.parse(date)); } catch (_) {}

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            FileTypeIcon(fileType: fileType, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fileName, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('$catDisplay • $formattedDate', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
          ],
        ),
      ),
    );
  }
}
