import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';

class SetupPasswordScreen extends ConsumerStatefulWidget {
  final String uid;
  final String token;

  const SetupPasswordScreen({super.key, required this.uid, required this.token});

  @override
  ConsumerState<SetupPasswordScreen> createState() => _SetupPasswordScreenState();
}

class _SetupPasswordScreenState extends ConsumerState<SetupPasswordScreen> {
  bool _loading = false;
  String? _generatedPassword;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.uid.isNotEmpty && widget.token.isNotEmpty) {
      _activate();
    }
  }

  Future<void> _activate() async {
    setState(() { _loading = true; _error = null; });
    try {
      final password = await ref.read(authApiProvider).activateAccount(
            uid: widget.uid,
            token: widget.token,
          );
      setState(() { _loading = false; _generatedPassword = password; });
    } catch (e) {
      setState(() { _loading = false; _error = 'Activation failed. This link may have expired.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activate Account')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: _buildContent(context),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_loading) {
      return const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Activating your account...')],
      );
    }

    if (_error != null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () => context.go('/login'), child: const Text('Back to Login')),
        ],
      );
    }

    if (_generatedPassword != null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(color: Colors.green.withOpacity(0.15), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 40),
          ),
          const SizedBox(height: 20),
          Text('Account Activated!', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text('Your temporary password is:', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SelectableText(
                  _generatedPassword!,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 2),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied!'))),
                  icon: const Icon(Icons.copy, size: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text('Please save this password. You can change it after logging in.', textAlign: TextAlign.center, style: TextStyle(color: Colors.orange)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity, height: 50,
            child: FilledButton(
              onPressed: () => context.go('/login'),
              child: const Text('Go to Login'),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}
