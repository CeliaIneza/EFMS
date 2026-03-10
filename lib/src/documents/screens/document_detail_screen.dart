import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../auth/auth_controller.dart';
import '../../auth/models/user_profile.dart';
import '../../common/async_value_view.dart';
import '../../common/date_fmt.dart';
import '../documents_controller.dart';

class DocumentDetailScreen extends ConsumerWidget {
  final String documentId;
  const DocumentDetailScreen({super.key, required this.documentId});

  Future<void> _download(BuildContext context, WidgetRef ref, String fileName) async {
    try {
      final res = await ref.read(documentsApiProvider).download(documentId);
      final bytes = res.data as List<int>;
      final dir = await getApplicationDocumentsDirectory();
      final safeName = fileName.isEmpty ? 'document_$documentId' : fileName;
      final out = File('${dir.path}${Platform.pathSeparator}$safeName');
      await out.writeAsBytes(bytes, flush: true);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved to ${out.path}')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Download failed: $e')),
      );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete document?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ref.read(documentsApiProvider).delete(documentId);
      await ref.read(documentsControllerProvider.notifier).refresh();
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Deleted.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final isAdmin = auth.user?.role == UserRole.admin;
    final doc = ref.watch(documentByIdProvider(documentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Document details')),
      body: AsyncValueView(
        value: doc,
        onRetry: () => ref.refresh(documentByIdProvider(documentId)),
        builder: (d) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(d.fileName.isEmpty ? '(Unnamed file)' : d.fileName,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              _MetaRow(label: 'Category', value: d.category),
              _MetaRow(label: 'Department', value: d.department),
              _MetaRow(label: 'Uploaded by', value: d.uploadedBy),
              _MetaRow(label: 'Upload date', value: fmtDate(d.uploadDate)),
              _MetaRow(label: 'File type', value: d.fileType),
              _MetaRow(label: 'Client name', value: d.clientName ?? '-'),
              _MetaRow(label: 'Client ID', value: d.clientId ?? '-'),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _download(context, ref, d.fileName),
                icon: const Icon(Icons.download),
                label: const Text('Download'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: isAdmin ? () => _delete(context, ref) : null,
                icon: const Icon(Icons.delete_outline),
                label: Text(isAdmin ? 'Delete' : 'Delete (admin only)'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;
  const _MetaRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: Theme.of(context).textTheme.labelLarge),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }
}

