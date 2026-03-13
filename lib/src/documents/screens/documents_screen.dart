import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../auth/auth_controller.dart';
import '../../core/api_services.dart';
import '../../departments/models/department.dart';
import '../documents_controller.dart';
import '../models/document.dart';
import '../models/document_filters.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> with WidgetsBindingObserver {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<EfmsDepartment> _departments = [];
  List<Map<String, dynamic>> _categories = [];
  bool _loadingMetadata = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollCtrl.addListener(_onScroll);
    _loadMetadata();
  }

  Future<void> _loadMetadata() async {
    setState(() => _loadingMetadata = true);
    try {
      final depts = await ref.read(departmentsApiProvider).getDepartments();
      final cats = await ref.read(documentsApiProvider).getCategories();
      setState(() { 
        _departments = depts; 
        _categories = cats;
        _loadingMetadata = false; 
      });
    } catch (_) {
      setState(() => _loadingMetadata = false);
    }
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(documentsControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(documentsControllerProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(documentsControllerProvider.notifier);
    final state = ref.watch(documentsControllerProvider);
    final isAdmin = ref.read(authControllerProvider).user?.isAdmin ?? false;

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) {
                    ctrl.setSearch(v);
                  },
                  decoration: const InputDecoration(
                    hintText: 'Search documents...',
                    prefixIcon: Icon(Icons.search),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () async {
                  await _showFilterSheet(context, ref, state.filters);
                },
                icon: const Icon(Icons.filter_alt_outlined),
                style: IconButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Breadcrumbs & Title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => ctrl.setFilters(const DocumentFilters()),
                child: Text('Files', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: (state.filters.department == null && state.filters.category == null) ? null : brandSlateText,
                  fontWeight: (state.filters.department == null && state.filters.category == null) ? FontWeight.bold : FontWeight.normal,
                )),
              ),
              if (state.filters.department != null) ...[
                const Icon(Icons.chevron_right, size: 20, color: brandSlateText),
                GestureDetector(
                  onTap: () => ctrl.setFilters(state.filters.copyWith(category: null)),
                  child: Text(
                    _loadingMetadata && _departments.isEmpty 
                      ? 'Loading...' 
                      : _departments.firstWhere(
                          (d) => d.id == state.filters.department, 
                          orElse: () => EfmsDepartment(id: '', name: '', displayName: state.filters.department!)
                        ).displayName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: state.filters.category == null ? null : brandSlateText,
                      fontWeight: state.filters.category == null ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
              if (state.filters.category != null) ...[
                const Icon(Icons.chevron_right, size: 20, color: brandSlateText),
                Text(state.filters.category!.replaceAll('_', ' ').toCapitalized(), 
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              ],
              const Spacer(),
              if (!state.isLoading)
                Text('${state.items.length} files total', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: brandSlateText)),
            ],
          ),
        ),

        // Document list / Browse mode
        Expanded(
          child: Builder(builder: (ctx) {
            final items = state.items;
            if (state.isLoading) return const Center(child: CircularProgressIndicator());
            if (state.error != null) {
              return Center(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 48, color: Color(0xFF94A3B8)),
                  const SizedBox(height: 8),
                  Text(state.error!, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () => ctrl.refresh(), child: const Text('Retry')),
                ],
              ));
            }

            // Hierarchical Arrangement: Department > Category > File
            final isSearch = state.search != null && state.search!.isNotEmpty;
            final isDeptSelected = state.filters.department != null;
            final isCatSelected = state.filters.category != null;

            if (!isSearch && !isCatSelected) {
              // Level 1: Show Departments as folders
              if (!isDeptSelected) {
                if (_loadingMetadata) return const Center(child: CircularProgressIndicator());
                return RefreshIndicator(
                  onRefresh: () async {
                    await _loadMetadata();
                    await ctrl.refresh();
                  },
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.5,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _departments.length,
                    itemBuilder: (ctx, i) {
                      final dept = _departments[i];
                      return InkWell(
                        onTap: () => ctrl.setFilters(state.filters.copyWith(department: dept.id)),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: brandSlate800.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: brandSlate700.withOpacity(0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.business_center_rounded, color: Theme.of(context).colorScheme.primary, size: 32),
                              const Spacer(),
                              Text(dept.displayName, 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                              const Text('DEPARTMENT', style: TextStyle(fontSize: 10, color: brandSlateText)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }

              // Level 2: Show Categories (HR, Technical, etc.) as folders within Department
              if (_loadingMetadata) return const Center(child: CircularProgressIndicator());
              
              final standardLabels = {
                'invoices': 'Invoices',
                'quotations': 'Quotations',
                'drafts': 'Drafts',
                'payments_bank_slips': 'Payments & Bank Slips',
                'hr_files': 'HR Files',
                'hr': 'HR',
                'reports': 'Reports',
                'bills': 'Bills',
                'others': 'Others',
              };

              return RefreshIndicator(
                onRefresh: () => ctrl.refresh(),
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (ctx, i) {
                    final catData = _categories[i];
                    final catId = (catData['value'] ?? catData['name'] ?? '').toString();
                    
                    // Priority for label: 
                    // 1. API label
                    // 2. Inferred from items
                    // 3. Standard fallback mapping
                    // 4. Raw ID capitalized
                    String catLabel = (catData['label'] ?? catData['display_name'] ?? '').toString();
                    if (catLabel.isEmpty) {
                      final itemWithCat = items.firstWhere((d) => d.category == catId, 
                        orElse: () => EfmsDocument.fromJson({'category': catId, 'category_display': ''}));
                      catLabel = itemWithCat.categoryDisplay;
                    }
                    if (catLabel.isEmpty) {
                      catLabel = standardLabels[catId] ?? catId.replaceAll('_', ' ').toCapitalized();
                    }
                    
                    final count = items.where((d) => d.category == catId && catId.isNotEmpty).length;
                    
                    return InkWell(
                      onTap: () => ctrl.setFilters(state.filters.copyWith(category: catId)),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: brandSlate800.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: brandSlate700.withOpacity(0.5)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.folder_copy_rounded, color: Colors.amber.shade700, size: 30),
                            const Spacer(),
                            Text(catLabel, 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('$count ITEMS', style: const TextStyle(fontSize: 10, color: brandSlateText)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }

            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: brandSlate800.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.folder_open_rounded, size: 64, color: brandSlateText),
                    ),
                    const SizedBox(height: 20),
                    Text('No documents found', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    const Text('Upload a document to get started', style: TextStyle(color: brandSlateText)),
                    if (state.filters.category != null || state.search != null)
                      TextButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          ctrl.setFilters(const DocumentFilters());
                        },
                        child: const Text('Clear All Filters'),
                      ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => ctrl.refresh(),
              child: ListView.separated(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: (state.items.isEmpty ? 0 : state.items.length) + (state.hasMore ? 1 : 1),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) {
                  if (i == state.items.length) {
                    if (state.hasMore) {
                      return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
                    }
                    return state.items.isEmpty ? const SizedBox.shrink() : const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('All documents loaded', style: TextStyle(color: brandSlateText, fontSize: 12))));
                  }
                  return _DocumentCard(
                    doc: items[i],
                    isAdmin: isAdmin,
                    onRefresh: () => ctrl.refresh(),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _showFilterSheet(BuildContext context, WidgetRef ref, DocumentFilters filters) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _FiltersSheet(
        initial: filters,
        onApply: (f) => ref.read(documentsControllerProvider.notifier).setFilters(f),
      ),
    );
  }
}

class DocumentsFloatingButton extends ConsumerWidget {
  const DocumentsFloatingButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FloatingActionButton.extended(
      onPressed: () => _pickAndUpload(context, ref),
      icon: const Icon(Icons.upload_rounded),
      label: const Text('Upload'),
    );
  }

  Future<void> _pickAndUpload(BuildContext context, WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(withData: false, allowMultiple: false);
    if (result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null) return;

    if (!context.mounted) return;

    // Fetch categories and departments for the form
    final categories = await ref.read(documentsApiProvider).getCategories();
    final departments = ref.read(authControllerProvider).user?.isAdmin == true
        ? await ref.read(departmentsApiProvider).getDepartments()
        : [];

    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _UploadSheet(
        filePath: path,
        fileName: result.files.single.name,
        categories: categories,
        departments: departments as dynamic,
        isAdmin: ref.read(authControllerProvider).user?.isAdmin ?? false,
        onUploaded: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document uploaded successfully!')));
          ref.read(documentsControllerProvider.notifier).refresh();
        },
      ),
    );
  }
}

class _DocumentCard extends ConsumerWidget {
  final EfmsDocument doc;
  final bool isAdmin;
  final VoidCallback onRefresh;

  const _DocumentCard({required this.doc, required this.isAdmin, required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String formattedDate = '';
    try { formattedDate = DateFormat('MMM d, yyyy').format(DateTime.parse(doc.uploadDate)); } catch (_) {}

    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FileTypeIcon(fileType: doc.fileType),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doc.fileName.isEmpty ? '(Unnamed file)' : doc.fileName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      children: [
                        _chip(doc.categoryDisplay.isEmpty ? doc.category : doc.categoryDisplay, const Color(0xFF3B82F6)),
                        if (doc.clientName != null && doc.clientName!.isNotEmpty)
                          _chip('Client: ${doc.clientName}', const Color(0xFF8B5CF6)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${doc.department} • $formattedDate • ${doc.fileSizeMb.toStringAsFixed(1)} MB',
                        style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (doc.uploadedByName.isNotEmpty)
                      Text('By ${doc.uploadedByName}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              // Actions
              PopupMenuButton<String>(
                onSelected: (v) => _onAction(context, ref, v),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'view', child: Row(children: [Icon(Icons.remove_red_eye_rounded, size: 18), SizedBox(width: 8), Text('View')])),
                  const PopupMenuItem(value: 'detail', child: Row(children: [Icon(Icons.info_outline, size: 18), SizedBox(width: 8), Text('Details')])),
                  const PopupMenuItem(value: 'download', child: Row(children: [Icon(Icons.download_rounded, size: 18), SizedBox(width: 8), Text('Download')])),
                  if (!doc.isFavorite)
                    const PopupMenuItem(value: 'favorite', child: Row(children: [Icon(Icons.star_border_rounded, size: 18), SizedBox(width: 8), Text('Favorite')])),
                  if (doc.isFavorite)
                    const PopupMenuItem(value: 'unfavorite', child: Row(children: [Icon(Icons.star_rounded, size: 18, color: Colors.amber), SizedBox(width: 8), Text('Unfavorite')])),
                  const PopupMenuItem(value: 'archive', child: Row(children: [Icon(Icons.archive_rounded, size: 18, color: Colors.orange), SizedBox(width: 8), Text('Archive', style: TextStyle(color: Colors.orange))])),
                  if (isAdmin)
                    const PopupMenuItem(value: 'permanent_delete', child: Row(children: [Icon(Icons.delete_forever, size: 18, color: Colors.red), SizedBox(width: 8), Text('Permanent Delete', style: TextStyle(color: Colors.red))])),
                ],
                child: const Icon(Icons.more_vert, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Future<void> _onAction(BuildContext context, WidgetRef ref, String action) async {
    final api = ref.read(documentsApiProvider);
    switch (action) {
      case 'view':
        await _viewFileNatively(context, api);
        break;
      case 'detail':
        context.push('/documents/${doc.id}');
        break;
      case 'download':
        await _downloadDoc(context, api);
        break;
      case 'favorite':
        await api.favoriteDocument(doc.id);
        onRefresh();
        break;
      case 'unfavorite':
        await api.unfavoriteDocument(doc.id);
        onRefresh();
        break;
      case 'archive':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Archive Document'),
            content: const Text('Move this document to the archive?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Archive', style: TextStyle(color: Colors.orange))),
            ],
          ),
        );
        if (confirmed == true) {
          try {
            await ref.read(documentsControllerProvider.notifier).archiveDocument(doc);
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document archived.')));
          } catch (e) {
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Archive failed: $e')));
          }
        }
        break;
      case 'permanent_delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Permanently Delete'),
            content: const Text('This action cannot be undone. Delete forever?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(onPressed: () => Navigator.pop(ctx, true), style: TextButton.styleFrom(foregroundColor: Colors.red), child: const Text('Delete Forever')),
            ],
          ),
        );
        if (confirmed == true) {
          await api.permanentDeleteDocument(doc.id);
          onRefresh();
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document permanently deleted.')));
        }
        break;
    }
  }

  Future<void> _downloadDoc(BuildContext context, DocumentsApi api) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preparing download...')));
    try {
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

  Future<void> _viewFileNatively(BuildContext context, DocumentsApi api) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening file...')));
    try {
      await api.viewDocument(doc.id);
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

// ─── Upload Sheet ──────────────────────────────────────────────────────────
class _UploadSheet extends StatefulWidget {
  final String filePath;
  final String fileName;
  final List<Map<String, dynamic>> categories;
  final dynamic departments;
  final bool isAdmin;
  final VoidCallback onUploaded;

  const _UploadSheet({
    required this.filePath,
    required this.fileName,
    required this.categories,
    required this.departments,
    required this.isAdmin,
    required this.onUploaded,
  });

  @override
  State<_UploadSheet> createState() => _UploadSheetState();
}

class _UploadSheetState extends State<_UploadSheet> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCategory;
  String? _selectedDeptId;
  String? _categoryDescription;
  final _clientName = TextEditingController();
  final _clientId = TextEditingController();
  final _description = TextEditingController();
  bool _uploading = false;
  double _progress = 0;

  @override
  void dispose() {
    _clientName.dispose();
    _clientId.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState!.save();
    setState(() { _uploading = true; _progress = 0; });
    try {
      // We pass through root via ref, so get from context
      final providerScope = ProviderScope.containerOf(context);
      final docsApi = providerScope.read(documentsApiProvider);
      await docsApi.upload(
        file: File(widget.filePath),
        category: _selectedCategory!,
        departmentId: _selectedDeptId,
        clientName: _clientName.text,
        clientId: _clientId.text,
        description: _description.text,
        categoryDescription: _categoryDescription,
        onProgress: (sent, total) {
          if (total != 0) setState(() => _progress = sent / total);
        },
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onUploaded();
    } catch (e) {
      setState(() { _uploading = false; _progress = 0; });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = widget.categories;
    final depts = widget.departments as List? ?? [];

    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                const Icon(Icons.upload_rounded, color: Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Text('Upload Document', style: Theme.of(context).textTheme.titleLarge),
              ]),
              const SizedBox(height: 4),
              Text(widget.fileName, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 16),

              // Category
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Category *', prefixIcon: Icon(Icons.category_outlined)),
                items: cats.map((c) => DropdownMenuItem(value: c['value']?.toString(), child: Text(c['label']?.toString() ?? ''))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                validator: (v) => v == null ? 'Please select a category' : null,
              ),
              if (_selectedCategory == 'others') ...[
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Category description *'),
                  onSaved: (v) => _categoryDescription = v,
                  validator: (v) => (_selectedCategory == 'others' && (v == null || v.isEmpty)) ? 'Required for "Others"' : null,
                ),
              ],
              const SizedBox(height: 12),

              // Department (admin only)
              if (widget.isAdmin && depts.isNotEmpty)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Department', prefixIcon: Icon(Icons.business_outlined)),
                  items: depts.map((d) => DropdownMenuItem<String>(value: d.id, child: Text(d.displayName))).toList(),
                  onChanged: (v) => setState(() => _selectedDeptId = v),
                ),
              if (widget.isAdmin && depts.isNotEmpty) const SizedBox(height: 12),

              // Client info
              TextFormField(controller: _clientName, decoration: const InputDecoration(labelText: 'Client Name (optional)', prefixIcon: Icon(Icons.person_outline))),
              const SizedBox(height: 12),
              TextFormField(controller: _clientId, decoration: const InputDecoration(labelText: 'Client ID (optional)', prefixIcon: Icon(Icons.badge_outlined))),
              const SizedBox(height: 12),
              TextFormField(controller: _description, maxLines: 2, decoration: const InputDecoration(labelText: 'Description (optional)', prefixIcon: Icon(Icons.description_outlined))),
              const SizedBox(height: 16),

              // Progress bar
              if (_uploading) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: _progress > 0 ? _progress : null, minHeight: 6),
                ),
                const SizedBox(height: 8),
                Text('Uploading... ${(_progress * 100).toStringAsFixed(0)}%', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
              ],

              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: _uploading ? null : _upload,
                  child: _uploading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Upload Document'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Filters Sheet ─────────────────────────────────────────────────────────
class _FiltersSheet extends StatefulWidget {
  final DocumentFilters initial;
  final Function(DocumentFilters) onApply;

  const _FiltersSheet({required this.initial, required this.onApply});

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  final _fileName = TextEditingController();
  final _clientName = TextEditingController();
  final _clientId = TextEditingController();
  final _uploadedBy = TextEditingController();
  String? _category;
  String? _fileType;
  String? _department;
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _fileName.text = widget.initial.fileName ?? '';
    _clientName.text = widget.initial.clientName ?? '';
    _clientId.text = widget.initial.clientId ?? '';
    _uploadedBy.text = widget.initial.uploadedBy ?? '';
    _category = widget.initial.category;
    _fileType = widget.initial.fileType;
    _department = widget.initial.department;
    _from = widget.initial.from;
    _to = widget.initial.to;
  }

  @override
  void dispose() {
    _fileName.dispose();
    _clientName.dispose();
    _clientId.dispose();
    _uploadedBy.dispose();
    super.dispose();
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: (_from != null && _to != null) ? DateTimeRange(start: _from!, end: _to!) : null,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        _from = picked.start;
        _to = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filter Documents', style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                  onPressed: () {
                    widget.onApply(const DocumentFilters());
                    Navigator.pop(context);
                  },
                  child: const Text('Reset All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Text Filters
            TextField(controller: _fileName, decoration: const InputDecoration(labelText: 'File Name', prefixIcon: Icon(Icons.description_outlined))),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: _clientName, decoration: const InputDecoration(labelText: 'Client Name', prefixIcon: Icon(Icons.person_outline)))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _clientId, decoration: const InputDecoration(labelText: 'Client ID', prefixIcon: Icon(Icons.badge_outlined)))),
              ],
            ),
            const SizedBox(height: 12),
            TextField(controller: _uploadedBy, decoration: const InputDecoration(labelText: 'Uploaded By (Email/Name)', prefixIcon: Icon(Icons.account_circle_outlined))),
            const SizedBox(height: 16),

            // Dropdowns
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_outlined)),
              items: [
                const DropdownMenuItem(value: null, child: Text('All Categories')),
                ...['invoices','quotations','drafts','payments_bank_slips','hr_files','reports','bills','others']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c.replaceAll('_', ' ').toCapitalized()))),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _fileType,
              decoration: const InputDecoration(labelText: 'File Type', prefixIcon: Icon(Icons.file_present_rounded)),
              items: [
                const DropdownMenuItem(value: null, child: Text('All Types')),
                ...['pdf','docx','xlsx','csv','jpg','png','txt'].map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase()))),
              ],
              onChanged: (v) => setState(() => _fileType = v),
            ),
            const SizedBox(height: 16),

            // Date Range
            InkWell(
              onTap: _selectDateRange,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: brandSlate700),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 20, color: brandSlateText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        (_from != null && _to != null) 
                          ? '${DateFormat('MMM d').format(_from!)} - ${DateFormat('MMM d, y').format(_to!)}'
                          : 'Select Date Range',
                        style: TextStyle(color: (_from != null) ? brandWhite : brandSlateText),
                      ),
                    ),
                    if (_from != null)
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() { _from = null; _to = null; }),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: () {
                  widget.onApply(DocumentFilters(
                    category: _category,
                    fileType: _fileType,
                    department: _department,
                    fileName: _fileName.text.isEmpty ? null : _fileName.text,
                    clientName: _clientName.text.isEmpty ? null : _clientName.text,
                    clientId: _clientId.text.isEmpty ? null : _clientId.text,
                    uploadedBy: _uploadedBy.text.isEmpty ? null : _uploadedBy.text,
                    from: _from,
                    to: _to,
                  ));
                  Navigator.pop(context);
                },
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

