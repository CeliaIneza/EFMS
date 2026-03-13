import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../auth/auth_controller.dart';
import '../../core/api_services.dart';
import '../models/document.dart';

class DocumentDetailScreen extends ConsumerWidget {
  final String documentId;
  const DocumentDetailScreen({super.key, required this.documentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<EfmsDocument>(
      future: ref.read(documentsApiProvider).getDocument(documentId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Details')),
            body: Center(child: Text('Error: ${snap.error}')),
          );
        }
        return _DetailBody(doc: snap.data!);
      },
    );
  }
}

class _DetailBody extends ConsumerWidget {
  final EfmsDocument doc;
  const _DetailBody({required this.doc});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.read(authControllerProvider).user?.isAdmin ?? false;
    String formattedDate = '';
    try { formattedDate = DateFormat('MMM d, yyyy – HH:mm').format(DateTime.parse(doc.uploadDate)); } catch (_) {}

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: 'Download',
            onPressed: () => _downloadDoc(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // File header
          GlassCard(
            child: Row(
              children: [
                FileTypeIcon(fileType: doc.fileType, size: 52),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.fileName, style: Theme.of(context).textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text('${doc.fileType.toUpperCase()} • ${doc.fileSizeMb.toStringAsFixed(2)} MB', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    if (doc.isFavorite) {
                      await ref.read(documentsApiProvider).unfavoriteDocument(doc.id);
                    } else {
                      await ref.read(documentsApiProvider).favoriteDocument(doc.id);
                    }
                  },
                  icon: Icon(doc.isFavorite ? Icons.star_rounded : Icons.star_border_rounded, color: doc.isFavorite ? Colors.amber : null),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Image Preview (if image)
          if (['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(doc.fileType.toLowerCase())) ...[
            GestureDetector(
              onTap: () => context.push(
                '/documents/viewer?url=${Uri.encodeComponent(doc.fileUrl)}&title=${Uri.encodeComponent(doc.fileName)}',
              ),
              child: Hero(
                tag: doc.fileUrl,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: doc.fileUrl,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 250,
                      color: brandSlate800,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 200,
                      color: Theme.of(context).colorScheme.surface,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Image preview unavailable'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Tap to expand', style: TextStyle(fontSize: 10, color: brandSlateText)),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Metadata
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Details', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 12),
                _row(context, 'Category', doc.categoryDisplay.isNotEmpty ? doc.categoryDisplay : doc.category),
                _row(context, 'Department', doc.department),
                _row(context, 'Uploaded by', doc.uploadedByName),
                _row(context, 'Upload date', formattedDate),
                if (doc.clientName != null && doc.clientName!.isNotEmpty) _row(context, 'Client Name', doc.clientName!),
                if (doc.clientId != null && doc.clientId!.isNotEmpty) _row(context, 'Client ID', doc.clientId!),
                if (doc.description.isNotEmpty) _row(context, 'Description', doc.description),
                if (doc.categoryDescription.isNotEmpty) _row(context, 'Category Note', doc.categoryDescription),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Status
          GlassCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statusChip(context, 'Archived', doc.isArchived, Colors.orange),
                _statusChip(context, 'Favorited', doc.isFavorite, Colors.amber),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Actions
          if (!doc.isArchived)
            OutlinedButton.icon(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Archive Document'),
                    content: const Text('Move this document to archive?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Archive', style: TextStyle(color: Colors.orange))),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) {
                  await ref.read(documentsApiProvider).archiveDocument(doc.id);
                  if (context.mounted) context.pop();
                }
              },
              icon: const Icon(Icons.archive_rounded, color: Colors.orange),
              label: const Text('Archive', style: TextStyle(color: Colors.orange)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.orange)),
            ),
          
          const SizedBox(height: 12),
          
          FilledButton.icon(
            onPressed: () => _openFileNatively(context, ref),
            icon: const Icon(Icons.remove_red_eye_rounded),
            label: const Text('View File'),
          ),

          const SizedBox(height: 12),

          if (isAdmin && doc.isArchived) ...[
            FilledButton.icon(
              onPressed: () async {
                await ref.read(documentsApiProvider).restoreDocument(doc.id);
                if (context.mounted) context.pop();
              },
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Restore'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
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
                if (confirmed == true && context.mounted) {
                  await ref.read(documentsApiProvider).permanentDeleteDocument(doc.id);
                  if (context.mounted) context.pop();
                }
              },
              icon: const Icon(Icons.delete_forever, color: Colors.red),
              label: const Text('Permanent Delete', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value.isNotEmpty ? value : '—', style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }

  Widget _statusChip(BuildContext context, String label, bool active, Color color) {
    return Column(
      children: [
        Icon(active ? Icons.check_circle_rounded : Icons.radio_button_unchecked, color: active ? color : Colors.grey, size: 22),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Future<void> _downloadDoc(BuildContext context, WidgetRef ref) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preparing download...')));
    try {
      final api = ref.read(documentsApiProvider);
      await api.viewDocument(doc.id);
      final resp = await api.downloadDocument(doc.id);
      if (resp.data == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${doc.fileName}');
      await file.writeAsBytes(resp.data!);
      await Share.shareXFiles([XFile(file.path)], text: doc.fileName);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Download failed: $e')));
    }
  }

  Future<void> _openFileNatively(BuildContext context, WidgetRef ref) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening file...')));
    try {
      final api = ref.read(documentsApiProvider);
      await api.viewDocument(doc.id); // Usage tracking
      final resp = await api.downloadDocument(doc.id);
      if (resp.data == null) return;
      
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${doc.fileName}');
      await file.writeAsBytes(resp.data!);
      
      await OpenFilex.open(file.path);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not open file: $e')));
    }
  }
}

