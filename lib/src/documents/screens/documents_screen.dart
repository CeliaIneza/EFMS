import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_controller.dart';
import '../../common/async_value_view.dart';
import '../documents_controller.dart';
import '../models/document.dart';
import '../models/document_filters.dart';
import 'filters_sheet.dart';

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  Future<void> _pickAndUpload(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authControllerProvider);
    final department = auth.user?.department ?? '';

    final result = await FilePicker.platform.pickFiles(withData: false);
    if (result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null) return;

    if (!context.mounted) return;
    final meta = await showModalBottomSheet<_UploadMeta>(
      context: context,
      isScrollControlled: true,
      builder: (_) => UploadMetaSheet(defaultDepartment: department),
    );
    if (meta == null) return;

    try {
      await ref.read(documentsApiProvider).upload(
            file: File(path),
            category: meta.category,
            department: meta.department,
            clientName: meta.clientName,
            clientId: meta.clientId,
            description: meta.description,
          );
      await ref.read(documentsControllerProvider.notifier).refresh();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploaded successfully.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    }
  }

  Future<void> _deleteDocument(BuildContext context, WidgetRef ref,
      String documentId, bool isAdmin) async {
    if (isAdmin) {
      // Show admin options
      final result = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Document'),
          content: const Text('Choose deletion option:'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop('archive'),
              child: const Text('Archive (Soft Delete)'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop('permanent'),
              child: const Text('Permanent Delete',
                  style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );

      if (result == null) return;

      try {
        if (result == 'permanent') {
          await ref
              .read(documentsControllerProvider.notifier)
              .permanentDeleteDocument(documentId);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document permanently deleted.')),
          );
        } else {
          await ref
              .read(documentsControllerProvider.notifier)
              .deleteDocument(documentId);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document archived.')),
          );
        }
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $e')),
        );
      }
    } else {
      // Staff can only archive
      try {
        await ref
            .read(documentsControllerProvider.notifier)
            .deleteDocument(documentId);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document archived.')),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Archive failed: $e')),
        );
      }
    }
  }

  Future<void> _restoreDocument(
      BuildContext context, WidgetRef ref, String documentId) async {
    try {
      await ref
          .read(documentsControllerProvider.notifier)
          .restoreDocument(documentId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document restored successfully.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Restore failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(documentsControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final isAdmin = auth.user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(state.showArchived ? 'Archived Documents' : 'Documents'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: state.showArchived
                  ? 'View Active Documents'
                  : 'View Archived Documents',
              onPressed: () => ref
                  .read(documentsControllerProvider.notifier)
                  .toggleArchiveView(),
              icon: Icon(state.showArchived ? Icons.unarchive : Icons.archive),
            ),
          IconButton(
            tooltip: 'Filters',
            onPressed: () async {
              final updated = await showModalBottomSheet<DocumentFilters>(
                context: context,
                isScrollControlled: true,
                builder: (_) => FiltersSheet(initial: state.filters),
              );
              if (updated != null) {
                await ref
                    .read(documentsControllerProvider.notifier)
                    .setFilters(updated);
              }
            },
            icon: const Icon(Icons.filter_alt),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: () =>
                ref.read(documentsControllerProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: !state.showArchived
          ? FloatingActionButton.extended(
              onPressed: () => _pickAndUpload(context, ref),
              icon: const Icon(Icons.upload),
              label: const Text('Upload'),
            )
          : null,
      body: Column(
        children: [
          if (state.showArchived)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.orange[50],
              child: Row(
                children: [
                  Icon(Icons.archive, color: Colors.orange[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You are viewing archived documents. Only admins can restore or permanently delete them.',
                      style: TextStyle(color: Colors.orange[700]),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: AsyncValueView(
              value: state.items,
              onRetry: () =>
                  ref.read(documentsControllerProvider.notifier).refresh(),
              builder: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      state.showArchived
                          ? 'No archived documents found.'
                          : 'No documents found for your access level.',
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final d = items[i];
                    return _buildDocumentTile(
                        context, ref, d, isAdmin, state.showArchived);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentTile(
    BuildContext context,
    WidgetRef ref,
    EfmsDocument document,
    bool isAdmin,
    bool isArchived,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isArchived ? Colors.orange[100] : Colors.blue[100],
        child: Icon(
          isArchived ? Icons.archive : Icons.description_outlined,
          color: isArchived ? Colors.orange[700] : Colors.blue[700],
        ),
      ),
      title: Text(
        document.fileName.isEmpty ? '(Unnamed file)' : document.fileName,
        style: TextStyle(
          fontWeight: isArchived ? FontWeight.normal : FontWeight.w500,
          color: isArchived ? Colors.grey[600] : null,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${document.department} • ${document.category}'),
          if (document.clientName != null)
            Text('Client: ${document.clientName}',
                style: const TextStyle(fontSize: 12)),
          if (document.uploadedBy.isNotEmpty)
            Text('Uploaded by: ${document.uploadedBy}',
                style: const TextStyle(fontSize: 12)),
        ],
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          switch (value) {
            case 'view':
              context.go('/documents/${document.id}');
              break;
            case 'download':
              _downloadDocument(context, ref, document.id);
              break;
            case 'archive':
              _deleteDocument(context, ref, document.id, isAdmin);
              break;
            case 'restore':
              _restoreDocument(context, ref, document.id);
              break;
            case 'permanent_delete':
              _permanentDeleteDocument(context, ref, document.id);
              break;
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'view',
            child: Row(
              children: [
                Icon(Icons.visibility),
                SizedBox(width: 8),
                Text('View Details'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'download',
            child: Row(
              children: [
                Icon(Icons.download),
                SizedBox(width: 8),
                Text('Download'),
              ],
            ),
          ),
          if (!isArchived)
            const PopupMenuItem(
              value: 'archive',
              child: Row(
                children: [
                  Icon(Icons.archive),
                  SizedBox(width: 8),
                  Text('Archive'),
                ],
              ),
            ),
          if (isArchived && isAdmin)
            const PopupMenuItem(
              value: 'restore',
              child: Row(
                children: [
                  Icon(Icons.restore),
                  SizedBox(width: 8),
                  Text('Restore'),
                ],
              ),
            ),
          if (isArchived && isAdmin)
            const PopupMenuItem(
              value: 'permanent_delete',
              child: Row(
                children: [
                  Icon(Icons.delete_forever, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Permanent Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
        ],
      ),
      onTap: () => context.go('/documents/${document.id}'),
    );
  }

  Future<void> _downloadDocument(
      BuildContext context, WidgetRef ref, String documentId) async {
    try {
      await ref.read(documentsApiProvider).download(documentId);
      // Handle file download - this would need platform-specific implementation
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download started...')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Download failed: $e')),
      );
    }
  }

  Future<void> _permanentDeleteDocument(
      BuildContext context, WidgetRef ref, String documentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permanent Delete'),
        content: const Text(
            'This action cannot be undone. Are you sure you want to permanently delete this document?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete Forever'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref
          .read(documentsControllerProvider.notifier)
          .permanentDeleteDocument(documentId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document permanently deleted.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }
}

class _UploadMeta {
  final String category;
  final String department;
  final String? clientName;
  final String? clientId;
  final String? description;

  const _UploadMeta({
    required this.category,
    required this.department,
    required this.clientName,
    required this.clientId,
    required this.description,
  });
}

class UploadMetaSheet extends StatefulWidget {
  final String defaultDepartment;
  const UploadMetaSheet({super.key, required this.defaultDepartment});

  @override
  State<UploadMetaSheet> createState() => _UploadMetaSheetState();
}

class _UploadMetaSheetState extends State<UploadMetaSheet> {
  final _formKey = GlobalKey<FormState>();
  final _category = TextEditingController();
  final _department = TextEditingController();
  final _clientName = TextEditingController();
  final _clientId = TextEditingController();
  final _description = TextEditingController();

  @override
  void initState() {
    super.initState();
    _department.text = widget.defaultDepartment;
  }

  @override
  void dispose() {
    _category.dispose();
    _department.dispose();
    _clientName.dispose();
    _clientId.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _UploadMeta(
        category: _category.text.trim(),
        department: _department.text.trim(),
        clientName:
            _clientName.text.trim().isEmpty ? null : _clientName.text.trim(),
        clientId: _clientId.text.trim().isEmpty ? null : _clientId.text.trim(),
        description:
            _description.text.trim().isEmpty ? null : _description.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Upload details',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category (e.g. Invoices, Reports)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _department,
                    decoration: const InputDecoration(
                      labelText: 'Department',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _clientName,
                    decoration: const InputDecoration(
                      labelText: 'Client name (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _clientId,
                    decoration: const InputDecoration(
                      labelText: 'Client ID (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _description,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
