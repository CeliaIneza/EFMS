import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_controller.dart';
import '../../common/async_value_view.dart';
import '../documents_controller.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(documentsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        actions: [
          IconButton(
            tooltip: 'Filters',
            onPressed: () async {
              final updated = await showModalBottomSheet<DocumentFilters>(
                context: context,
                isScrollControlled: true,
                builder: (_) => FiltersSheet(initial: state.filters),
              );
              if (updated != null) {
                await ref.read(documentsControllerProvider.notifier).setFilters(updated);
              }
            },
            icon: const Icon(Icons.filter_alt),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.read(documentsControllerProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _pickAndUpload(context, ref),
        icon: const Icon(Icons.upload),
        label: const Text('Upload'),
      ),
      body: AsyncValueView(
        value: state.items,
        onRetry: () => ref.read(documentsControllerProvider.notifier).refresh(),
        builder: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No documents found for your access level.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final d = items[i];
              return ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(d.fileName.isEmpty ? '(Unnamed file)' : d.fileName),
                subtitle: Text('${d.department} • ${d.category}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/documents/${d.id}'),
              );
            },
          );
        },
      ),
    );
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
        clientName: _clientName.text.trim().isEmpty ? null : _clientName.text.trim(),
        clientId: _clientId.text.trim().isEmpty ? null : _clientId.text.trim(),
        description: _description.text.trim().isEmpty ? null : _description.text.trim(),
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
            Text('Upload details', style: Theme.of(context).textTheme.titleLarge),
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
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _department,
                    decoration: const InputDecoration(
                      labelText: 'Department',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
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

