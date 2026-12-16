import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/admin_provider.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin/admin_guard.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';

/// Pregled registrovanih korisnika sa brojem termina i mogućnošću brisanja.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdminProvider>().loadUsers();
      context.read<BookingProvider>().loadAllBookings();
    });
  }

  Future<void> _delete(AppUser user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Obrisati korisnika?', style: AppTheme.serif(size: 24)),
        content: Text(
          'Nalog korisnika ${user.name} biće obrisan.',
          style: AppTheme.sans(size: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Odustani')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Obriši')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<AdminProvider>().deleteUser(user.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Korisnik je obrisan.')));
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final bookings = context.watch<BookingProvider>().allBookings;

    Widget body;
    if (admin.isLoading && admin.users.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (admin.error != null) {
      body = EmptyState(
        icon: Icons.wifi_off_outlined,
        title: 'Greška pri učitavanju',
        message: admin.error,
        actionLabel: 'Pokušaj ponovo',
        onAction: admin.loadUsers,
      );
    } else if (admin.users.isEmpty) {
      body = const EmptyState(icon: Icons.people_outline, title: 'Nema registrovanih korisnika');
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: admin.users.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final user = admin.users[index];
          final count = bookings.where((b) => b.userId == user.id).length;

          return AppCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.surfaceLight,
                  child: Text(user.name[0], style: AppTheme.serif(size: 20, color: AppColors.gold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: AppTheme.sans(size: 14, weight: FontWeight.w600)),
                      Text(user.email, style: AppTheme.sans(size: 12, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text('Termina: $count', style: AppTheme.sans(size: 11, color: AppColors.gold)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Obriši korisnika',
                  icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                  onPressed: () => _delete(user),
                ),
              ],
            ),
          );
        },
      );
    }

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: const Text('Korisnici')),
        body: body,
      ),
    );
  }
}
