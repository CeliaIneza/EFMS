import 'package:flutter/material.dart';

import '../models/document_filters.dart';

class FiltersSheet extends StatefulWidget {
  final DocumentFilters initial;
  const FiltersSheet({super.key, required this.initial});

  @override
  State<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<FiltersSheet> {
  late final TextEditingController _q;
  late final TextEditingController _fileName;
  late final TextEditingController _clientName;
  late final TextEditingController _clientId;
  late final TextEditingController _department;
  late final TextEditingController _category;
  late final TextEditingController _fileType;
  late final TextEditingController _uploadedBy;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _q = TextEditingController(text: widget.initial.query ?? '');
    _fileName = TextEditingController(text: widget.initial.fileName ?? '');
    _clientName = TextEditingController(text: widget.initial.clientName ?? '');
    _clientId = TextEditingController(text: widget.initial.clientId ?? '');
    _department = TextEditingController(text: widget.initial.department ?? '');
    _category = TextEditingController(text: widget.initial.category ?? '');
    _fileType = TextEditingController(text: widget.initial.fileType ?? '');
    _uploadedBy = TextEditingController(text: widget.initial.uploadedBy ?? '');
    _from = widget.initial.from;
    _to = widget.initial.to;
  }

  @override
  void dispose() {
    _q.dispose();
    _fileName.dispose();
    _clientName.dispose();
    _clientId.dispose();
    _department.dispose();
    _category.dispose();
    _fileType.dispose();
    _uploadedBy.dispose();
    super.dispose();
  }

  Future<void> _pickFrom() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _from ?? DateTime.now(),
    );
    if (d == null) return;
    setState(() => _from = DateTime(d.year, d.month, d.day));
  }

  Future<void> _pickTo() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _to ?? DateTime.now(),
    );
    if (d == null) return;
    setState(() => _to = DateTime(d.year, d.month, d.day, 23, 59, 59));
  }

  void _apply() {
    Navigator.of(context).pop(
      DocumentFilters(
        query: _q.text.trim().isEmpty ? null : _q.text.trim(),
        fileName: _fileName.text.trim().isEmpty ? null : _fileName.text.trim(),
        clientName: _clientName.text.trim().isEmpty ? null : _clientName.text.trim(),
        clientId: _clientId.text.trim().isEmpty ? null : _clientId.text.trim(),
        department: _department.text.trim().isEmpty ? null : _department.text.trim(),
        category: _category.text.trim().isEmpty ? null : _category.text.trim(),
        from: _from,
        to: _to,
        fileType: _fileType.text.trim().isEmpty ? null : _fileType.text.trim(),
        uploadedBy: _uploadedBy.text.trim().isEmpty ? null : _uploadedBy.text.trim(),
      ),
    );
  }

  void _clear() {
    Navigator.of(context).pop(DocumentFilters.empty);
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
            Row(
              children: [
                Expanded(
                  child: Text('Search & filters', style: Theme.of(context).textTheme.titleLarge),
                ),
                TextButton(onPressed: _clear, child: const Text('Clear')),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _q,
              decoration: const InputDecoration(
                labelText: 'Quick search (q)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _fileName,
              decoration: const InputDecoration(
                labelText: 'File name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _clientName,
                    decoration: const InputDecoration(
                      labelText: 'Client name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _clientId,
                    decoration: const InputDecoration(
                      labelText: 'Client ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _department,
                    decoration: const InputDecoration(
                      labelText: 'Department',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fileType,
                    decoration: const InputDecoration(
                      labelText: 'File type (pdf, docx...)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _uploadedBy,
                    decoration: const InputDecoration(
                      labelText: 'Uploaded by',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickFrom,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_from == null ? 'From date' : _from!.toIso8601String().substring(0, 10)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTo,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(_to == null ? 'To date' : _to!.toIso8601String().substring(0, 10)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _apply,
              icon: const Icon(Icons.search),
              label: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }
}

