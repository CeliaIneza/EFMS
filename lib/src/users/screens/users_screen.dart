import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../core/api_services.dart';
import '../../departments/models/department.dart';
import '../../users/models/user.dart';
import '../users_controller.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  List<EfmsRole> _roles = [];
  List<EfmsDepartment> _departments = [];
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadMetadata();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(usersControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMetadata() async {
    try {
      final roles = await ref.read(usersApiProvider).getRoles();
      final depts = await ref.read(departmentsApiProvider).getDepartments();
      setState(() { _roles = roles; _departments = depts; });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(usersControllerProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => ref.read(usersControllerProvider.notifier).setSearch(v),
            decoration: const InputDecoration(hintText: 'Search users...', prefixIcon: Icon(Icons.search), contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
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
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                            child: const Icon(Icons.cloud_off_rounded, color: Colors.red, size: 40),
                          ),
                          const SizedBox(height: 16),
                          const Text('Sync failed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(state.error!, textAlign: TextAlign.center, style: const TextStyle(color: brandSlateText)),
                          ),
                          const SizedBox(height: 24),
                          FilledButton(onPressed: () => ref.read(usersControllerProvider.notifier).refresh(), child: const Text('Retry')),
                        ],
                      ),
                    )
                  : state.items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(color: brandSlate800.withOpacity(0.3), shape: BoxShape.circle),
                                child: const Icon(Icons.group_outlined, size: 64, color: brandSlateText),
                              ),
                              const SizedBox(height: 20),
                              Text(state.search == null ? 'No users yet' : 'No users found', style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 8),
                              Text(state.search == null ? 'Invite your first team member' : 'Try a different search term', style: const TextStyle(color: brandSlateText)),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => ref.read(usersControllerProvider.notifier).refresh(),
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
                                return state.items.isEmpty ? const SizedBox.shrink() : const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('No more users', style: TextStyle(color: brandSlateText, fontSize: 12))));
                              }
                              return _UserCard(
                                user: state.items[i],
                                roles: _roles,
                                departments: _departments,
                                onUpdate: () => ref.read(usersControllerProvider.notifier).refresh(),
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }
}

class _UserCard extends ConsumerWidget {
  final EfmsUser user;
  final List<EfmsRole> roles;
  final List<EfmsDepartment> departments;
  final VoidCallback onUpdate;

  const _UserCard({required this.user, required this.roles, required this.departments, required this.onUpdate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initials = user.fullName.isEmpty ? 'U' : user.fullName.split(' ').map((e) => e.isEmpty ? '' : e[0]).take(2).join().toUpperCase();
    String joined = '';
    try { joined = DateFormat('MMM d, yyyy').format(DateTime.parse(user.dateJoined)); } catch (_) {}

    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: user.isAdmin ? const Color(0xFF3B82F6) : const Color(0xFF8B5CF6),
                child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(user.fullName, style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        _badge(user.isActive ? 'Active' : 'Inactive', user.isActive ? Colors.green : Colors.red),
                      ],
                    ),
                    Text(user.email, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (v) => _onAction(context, ref, v),
                itemBuilder: (_) => [
                  if (!user.isActive) const PopupMenuItem(value: 'activate', child: Row(children: [Icon(Icons.check_circle_outline, size: 18, color: Colors.green), SizedBox(width: 8), Text('Activate')])),
                  if (user.isActive) const PopupMenuItem(value: 'deactivate', child: Row(children: [Icon(Icons.block_rounded, size: 18, color: Colors.red), SizedBox(width: 8), Text('Deactivate')])),
                  const PopupMenuItem(value: 'change_role', child: Row(children: [Icon(Icons.admin_panel_settings_outlined, size: 18), SizedBox(width: 8), Text('Change Role')])),
                  const PopupMenuItem(value: 'change_dept', child: Row(children: [Icon(Icons.business_outlined, size: 18), SizedBox(width: 8), Text('Change Department')])),
                  const PopupMenuItem(value: 'resend', child: Row(children: [Icon(Icons.email_outlined, size: 18), SizedBox(width: 8), Text('Resend Invitation')])),
                  if (user.resetRequested) const PopupMenuItem(value: 'approve_reset', child: Row(children: [Icon(Icons.lock_reset_rounded, size: 18, color: Colors.orange), SizedBox(width: 8), Text('Approve Reset Request')])),
                ],
                child: const Icon(Icons.more_vert, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(children: [
            _chip(user.roleName, const Color(0xFF3B82F6)),
            const SizedBox(width: 6),
            _chip(user.departmentName, const Color(0xFF8B5CF6)),
          ]),
          const SizedBox(height: 4),
          Text('Joined $joined', style: Theme.of(context).textTheme.bodySmall),
          if (user.resetRequested)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(children: [
                const Icon(Icons.lock_reset_rounded, size: 14, color: Colors.orange),
                const SizedBox(width: 4),
                Text('Password reset requested', style: const TextStyle(color: Colors.orange, fontSize: 12)),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
    child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
  );

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
  );

  Future<void> _onAction(BuildContext context, WidgetRef ref, String action) async {
    final api = ref.read(usersApiProvider);
    switch (action) {
      case 'activate':
        await api.activateUser(user.id);
        onUpdate();
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${user.fullName} activated.')));
        break;
      case 'deactivate':
        await api.deactivateUser(user.id);
        onUpdate();
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${user.fullName} deactivated.')));
        break;
      case 'change_role':
        if (roles.isEmpty) return;
        final roleId = await _showPickerDialog(context, 'Change Role',
            roles.map((r) => MapEntry(r.id, r.name)).toList());
        if (roleId != null) {
          await api.assignRole(user.id, roleId);
          onUpdate();
        }
        break;
      case 'change_dept':
        if (departments.isEmpty) return;
        final deptId = await _showPickerDialog(context, 'Change Department',
            departments.map((d) => MapEntry(d.id, d.displayName)).toList());
        if (deptId != null) {
          await api.assignDepartment(user.id, deptId);
          onUpdate();
        }
        break;
      case 'resend':
        await api.resendInvitation(user.id);
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invitation resent.')));
        break;
      case 'approve_reset':
        await api.approveReset(user.id);
        onUpdate();
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reset approved. User will receive email.')));
        break;
    }
  }

  Future<String?> _showPickerDialog(BuildContext context, String title, List<MapEntry<String, String>> options) async {
    return showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title),
        children: options.map((e) => SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, e.key),
          child: Text(e.value),
        )).toList(),
      ),
    );
  }
}

// ─── Invite User FAB / Button ──────────────────────────────────────────────
class InviteUserButton extends ConsumerWidget {
  const InviteUserButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FloatingActionButton.extended(
      onPressed: () => _showInviteDialog(context, ref),
      icon: const Icon(Icons.person_add_rounded),
      label: const Text('Invite User'),
    );
  }

  Future<void> _showInviteDialog(BuildContext context, WidgetRef ref) async {
    final depts = await ref.read(departmentsApiProvider).getDepartments();
    final roles = await ref.read(usersApiProvider).getRoles();
    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (_) => _InviteDialog(departments: depts, roles: roles, onInvited: () {}),
    );
  }
}

class _InviteDialog extends ConsumerStatefulWidget {
  final List<EfmsDepartment> departments;
  final List<EfmsRole> roles;
  final VoidCallback onInvited;

  const _InviteDialog({required this.departments, required this.roles, required this.onInvited});

  @override
  ConsumerState<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends ConsumerState<_InviteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  String? _selectedDeptId;
  String? _selectedRoleId;
  bool _loading = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    try {
      await ref.read(usersApiProvider).createUser(
        email: _email.text.trim(),
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        departmentId: _selectedDeptId!,
        roleId: _selectedRoleId!,
      );
      if (!mounted) return;
      Navigator.pop(context);
      widget.onInvited();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invitation sent! User will receive an email.')));
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      
      String errorMsg = e.toString();
      if (e is DioException && e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map) {
          errorMsg = data.entries.map((ent) => '${ent.key}: ${ent.value}').join('\n');
        }
      }
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $errorMsg'),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 5),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(children: [Icon(Icons.person_add_rounded, color: Color(0xFF3B82F6)), SizedBox(width: 8), Text('Invite User')]),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Expanded(child: TextFormField(controller: _firstName, decoration: const InputDecoration(labelText: 'First Name'), validator: (v) => (v?.isEmpty ?? true) ? 'Required' : null)),
                const SizedBox(width: 8),
                Expanded(child: TextFormField(controller: _lastName, decoration: const InputDecoration(labelText: 'Last Name'), validator: (v) => (v?.isEmpty ?? true) ? 'Required' : null)),
              ]),
              const SizedBox(height: 12),
              TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address'), validator: (v) => (v?.isEmpty ?? true) ? 'Required' : null),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Department'),
                items: widget.departments.map((d) => DropdownMenuItem(value: d.id, child: Text(d.displayName))).toList(),
                onChanged: (v) => setState(() => _selectedDeptId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Role'),
                items: widget.roles.map((r) => DropdownMenuItem(value: r.id, child: Text(r.name))).toList(),
                onChanged: (v) => setState(() => _selectedRoleId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Send Invitation'),
        ),
      ],
    );
  }
}
