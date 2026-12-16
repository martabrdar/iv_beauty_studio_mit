import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../empty_state.dart';

/// Zaštita administratorskih ekrana – samo admin vidi [child].
class AdminGuard extends StatelessWidget {
  const AdminGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    if (isAdmin) return child;

    return Scaffold(
      appBar: AppBar(),
      body: const Center(
        child: EmptyState(
          icon: Icons.lock_outline,
          title: 'Nemate pristup',
          message: 'Ovaj deo aplikacije dostupan je samo administratoru.',
        ),
      ),
    );
  }
}
