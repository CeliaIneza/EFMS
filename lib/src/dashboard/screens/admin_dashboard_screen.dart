import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_services.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: FutureBuilder(
        future: ref.read(dashboardApiProvider).getDashboardStats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading dashboard: ${snapshot.error}'),
            );
          }

          final stats = snapshot.data ?? {};

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Cards
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      _buildStatCard(
                        context,
                        'Total Documents',
                        stats['total_documents']?.toString() ?? '0',
                        Icons.folder,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        context,
                        'Total Users',
                        stats['total_users']?.toString() ?? '0',
                        Icons.people,
                        Colors.green,
                      ),
                      _buildStatCard(
                        context,
                        'Departments',
                        stats['total_departments']?.toString() ?? '0',
                        Icons.business,
                        Colors.orange,
                      ),
                      _buildStatCard(
                        context,
                        'Storage Used',
                        _formatFileSize(stats['storage_used'] ?? 0),
                        Icons.storage,
                        Colors.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions
                  Text(
                    stats['total_documents']?.toString() ?? '0',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildQuickActions(context),
                  const SizedBox(height: 24),

                  // Recent Activity
                  const Text(
                    'Recent Activity',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildRecentActivity(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.person_add, color: Colors.blue),
          title: const Text('Invite New User'),
          subtitle: const Text('Send invitation to new team member'),
          onTap: () => context.go('/users'),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.upload_file, color: Colors.green),
          title: const Text('Upload Document'),
          subtitle: const Text('Add new document to the system'),
          onTap: () => context.go('/documents'),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.add_business, color: Colors.orange),
          title: const Text('Create Department'),
          subtitle: const Text('Add new department'),
          onTap: () => context.go('/departments'),
        ),
      ],
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent activities will appear here',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.go('/logs'),
              child: const Text('View All Logs'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatFileSize(dynamic sizeInBytes) {
    if (sizeInBytes == null) return '0 B';
    final size = sizeInBytes is int
        ? sizeInBytes
        : int.tryParse(sizeInBytes.toString()) ?? 0;
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
