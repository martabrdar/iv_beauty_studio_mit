import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../navigation/app_routes.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/admin/admin_guard.dart';
import '../../widgets/admin/stat_card.dart';
import '../../widgets/booking/booking_card.dart';
import '../../widgets/category_filter.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gold_button.dart';
import '../../widgets/section_header.dart';

/// Admin dashboard: statistika salona i pregled svih termina
/// sa mogućnošću promene statusa (potvrdi, završi, otkaži).
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const String _all = 'Svi';
  String _statusFilter = _all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<BookingProvider>().loadAllBookings();
    });
  }

  Future<void> _changeStatus(Booking booking, BookingStatus status) async {
    await context.read<BookingProvider>().updateStatus(booking.id, status);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Status promenjen: ${status.label}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final bookings = provider.recentBookings
        .where((b) => _statusFilter == _all || b.status.label == _statusFilter)
        .toList();

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: const Text('Admin panel')),
        body: RefreshIndicator(
          color: AppColors.gold,
          onRefresh: provider.loadAllBookings,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(eyebrow: 'Administracija', title: 'Pregled salona'),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.35,
                  children: [
                    StatCard(
                      icon: Icons.event_note_outlined,
                      label: 'Ukupno termina',
                      value: '${provider.totalCount}',
                    ),
                    StatCard(
                      icon: Icons.today_outlined,
                      label: 'Danas',
                      value: '${provider.todayCount}',
                    ),
                    StatCard(
                      icon: Icons.event_available_outlined,
                      label: 'Aktivne rezervacije',
                      value: '${provider.activeCount}',
                    ),
                    StatCard(
                      icon: Icons.payments_outlined,
                      label: 'Prihod',
                      value: Formatters.price(provider.revenue),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: GoldButton(
                        label: 'Usluge',
                        icon: Icons.spa_outlined,
                        outlined: true,
                        compact: true,
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.adminServices),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GoldButton(
                        label: 'Korisnici',
                        icon: Icons.people_outline,
                        outlined: true,
                        compact: true,
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.adminUsers),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Termini', style: AppTheme.serif(size: 26)),
              ),
              const SizedBox(height: 12),
              CategoryFilter(
                categories: [_all, ...BookingStatus.values.map((s) => s.label)],
                selected: _statusFilter,
                onSelected: (value) => setState(() => _statusFilter = value),
              ),
              const SizedBox(height: 16),
              if (provider.isLoading && provider.allBookings.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (bookings.isEmpty)
                const EmptyState(icon: Icons.event_busy_outlined, title: 'Nema termina')
              else
                for (final booking in bookings)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: BookingCard(
                      booking: booking,
                      showClient: true,
                      trailing: _StatusMenu(
                        onSelected: (status) => _changeStatus(booking, status),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Meni sa tri tačke za promenu statusa termina.
class _StatusMenu extends StatelessWidget {
  const _StatusMenu({required this.onSelected});

  final ValueChanged<BookingStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<BookingStatus>(
      icon: const Icon(Icons.more_vert, color: AppColors.textMuted, size: 20),
      color: AppColors.surfaceLight,
      tooltip: 'Promeni status',
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final status in BookingStatus.values)
          PopupMenuItem(value: status, child: Text(status.label, style: AppTheme.sans())),
      ],
    );
  }
}
