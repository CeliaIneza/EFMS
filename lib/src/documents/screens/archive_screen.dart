import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../auth/auth_controller.dart';
import '../../core/api_services.dart';
import '../documents_controller.dart';
import '../models/document.dart';

class ArchiveScreen extends ConsumerStatefulWidget {
  const ArchiveScreen({super.key});

  @override
  ConsumerState<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends ConsumerState<ArchiveScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(archiveControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(archiveControllerProvider);
    final isAdmin = ref.read(authControllerProvider).user?.isAdmin ?? false;

    if (state.isLoading) return const Center(child: CircularProgressIndicator());
    
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.cloud_off_rounded, color: Colors.red, size: 40),
            ),
            const SizedBox(height: 16),
            Text('Sync failed', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(state.error!, style: const TextStyle(color: brandSlateText)),
            const SizedBox(height: 20),
            FilledButton(onPressed: () => ref.read(archiveControllerProvider.notifier).refresh(), child: const Text('Retry')),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: brandSlate800.withOpacity(0.3), shape: BoxShape.circle),
              child: const Icon(Icons.inventory_2_outlined, size: 64, color: brandSlateText),
            ),
            const SizedBox(height: 20),
            Text('Archive is empty', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Archived documents will appear here', style: TextStyle(color: brandSlateText)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.orange.withOpacity(0.1),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.orange, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(
                isAdmin ? 'Admins can restore or permanently delete archived documents.'
                        : 'Contact an administrator to restore documents.',
                style: const TextStyle(color: Colors.orange, fontSize: 12),
              )),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(archiveControllerProvider.notifier).refresh(),
            child: ListView.separated(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: state.items.length + (state.hasMore ? 1 : 1),
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                if (i == state.items.length) {
                  if (state.hasMore) {
                    return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
                  }
                  return state.items.isEmpty ? const SizedBox.shrink() : const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('End of archive', style: TextStyle(color: brandSlateText, fontSize: 12))));
                }
                return _ArchivedDocCard(
                  doc: state.items[i],
                  isAdmin: isAdmin,
                  onRefresh: () => ref.read(archiveControllerProvider.notifier).refresh(),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ArchivedDocCard extends ConsumerWidget {
  final EfmsDocument doc;
  final bool isAdmin;
  final VoidCallback onRefresh;

  const _ArchivedDocCard({required this.doc, required this.isAdmin, required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String formattedDate = '';
    try { formattedDate = DateFormat('MMM d, yyyy').format(DateTime.parse(doc.uploadDate)); } catch (_) {}

    return GlassCard(
      borderColor: Colors.orange.withOpacity(0.3),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          FileTypeIcon(fileType: doc.fileType),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.fileName.isEmpty ? '(Unnamed)' : doc.fileName,
                    style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${doc.categoryDisplay} • $formattedDate', style: Theme.of(context).textTheme.bodySmall),
                Text(doc.uploadedByName.isNotEmpty ? 'By ${doc.uploadedByName}' : '', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) => _onAction(context, ref, v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'download', child: Row(children: [Icon(Icons.download_rounded, size: 18), SizedBox(width: 8), Text('Download')])),
              if (isAdmin) const PopupMenuItem(value: 'restore', child: Row(children: [Icon(Icons.restore_rounded, size: 18, color: Colors.green), SizedBox(width: 8), Text('Restore', style: TextStyle(color: Colors.green))])),
              if (isAdmin) const PopupMenuItem(value: 'permanent_delete', child: Row(children: [Icon(Icons.delete_forever, size: 18, color: Colors.red), SizedBox(width: 8), Text('Permanent Delete', style: TextStyle(color: Colors.red))])),
            ],
            child: const Icon(Icons.more_vert, size: 20),
          ),
        ],
      ),
    );
  }

  Future<void> _onAction(BuildContext context, WidgetRef ref, String action) async {
    final api = ref.read(documentsApiProvider);
    switch (action) {
      case 'restore':
        try {
          await ref.read(archiveControllerProvider.notifier).restoreDocument(doc, ref);
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document restored successfully.')));
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Restore failed: $e')));
        }
        break;
      case 'permanent_delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Permanently Delete'),
            content: const Text('This cannot be undone.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(ctx, true), style: TextButton.styleFrom(foregroundColor: Colors.red), child: const Text('Delete Forever')),
            ],
          ),
        );
        if (confirmed == true) {
          await api.permanentDeleteDocument(doc.id);
          onRefresh();
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permanently deleted.')));
        }
        break;
      case 'download':
        try {
          final resp = await api.downloadDocument(doc.id);
          if (resp.data == null) return;
          final dir = await getTemporaryDirectory();
          final file = File('${dir.path}/${doc.fileName}');
          await file.writeAsBytes(resp.data!);
          await Share.shareXFiles([XFile(file.path)], text: doc.fileName);
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Download failed: $e')));
        }
        break;
    }
  }
}
