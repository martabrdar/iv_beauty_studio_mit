import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../models/booking.dart';
import '../navigation/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_card.dart';
import '../widgets/booking/booking_card.dart';
import '../widgets/booking/reschedule_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/gold_button.dart';
import '../widgets/section_header.dart';
import '../widgets/segment_toggle.dart';

/// Profil korisnika i istorija termina (predstojeći i prošli).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _tab = 0; // 0 = predstojeći, 1 = prošli
  String? _loadedForUserId;

  /// Učitava termine kad se korisnik prijavi (ili promeni nalog).
  void _syncBookings(AppUser? user) {
    if (user?.id == _loadedForUserId) return;
    _loadedForUserId = user?.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bookings = context.read<BookingProvider>();
      if (user == null) {
        bookings.clear();
      } else {
        bookings.loadMyBookings(user.id);
      }
    });
  }

  Future<void> _cancel(Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Otkazati termin?', style: AppTheme.serif(size: 24)),
        content: Text(
          'Termin "${booking.serviceName}" biće otkazan.',
          style: AppTheme.sans(size: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Ne')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Otkaži termin')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<BookingProvider>().cancelBooking(booking.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Termin je otkazan.')));
  }

  Future<void> _editName(AppUser user) async {
    final controller = TextEditingController(text: user.name);
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Izmena profila', style: AppTheme.serif(size: 24)),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            validator: Validators.name,
            style: AppTheme.sans(),
            decoration: const InputDecoration(hintText: 'Ime i prezime'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Odustani')),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, controller.text);
            },
            child: const Text('Sačuvaj'),
          ),
        ],
      ),
    );
    if (newName == null || !mounted) return;
    await context.read<AuthProvider>().updateName(newName);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profil je ažuriran.')));
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    context.read<NavigationProvider>().setTab(AppTab.home);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    _syncBookings(auth.user);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
      children: [
        const SectionHeader(eyebrow: 'Moj nalog', title: 'Istorija termina'),
        const SizedBox(height: 24),
        if (auth.user == null) ..._buildGuest() else ..._buildUser(auth.user!),
      ],
    );
  }

  List<Widget> _buildGuest() {
    return [
      AppCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Gost korisnik', style: AppTheme.serif(size: 20)),
                  const SizedBox(height: 2),
                  Text('Prijavite se za pun pristup',
                      style: AppTheme.sans(size: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            GoldButton(
              label: 'Prijava',
              outlined: true,
              compact: true,
              expanded: false,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      AppCard(
        child: Column(
          children: [
            Text(
              'Prijavite se da biste videli vaše termine.',
              textAlign: TextAlign.center,
              style: AppTheme.sans(size: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            GoldButton(
              label: 'Prijavi se',
              expanded: false,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
              child: Text('Napravite nalog', style: AppTheme.sans(size: 12, color: AppColors.gold)),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildUser(AppUser user) {
    final bookings = context.watch<BookingProvider>();
    final list = _tab == 0 ? bookings.upcoming : bookings.past;

    return [
      AppCard(
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.surfaceLight,
              child: Text(user.name[0], style: AppTheme.serif(size: 24, color: AppColors.gold)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: AppTheme.serif(size: 20)),
                  Text(user.email, style: AppTheme.sans(size: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Izmeni profil',
              icon: const Icon(Icons.edit_outlined, color: AppColors.gold, size: 20),
              onPressed: () => _editName(user),
            ),
            IconButton(
              tooltip: 'Odjava',
              icon: const Icon(Icons.logout, color: AppColors.textMuted, size: 20),
              onPressed: _logout,
            ),
          ],
        ),
      ),
      if (user.isAdmin) ...[
        const SizedBox(height: 12),
        GoldButton(
          label: 'Admin panel',
          icon: Icons.admin_panel_settings_outlined,
          onPressed: () => Navigator.pushNamed(context, AppRoutes.adminDashboard),
        ),
      ],
      const SizedBox(height: 20),
      SegmentToggle(
        labels: ['Predstojeći (${bookings.upcoming.length})', 'Prošli (${bookings.past.length})'],
        selectedIndex: _tab,
        onChanged: (i) => setState(() => _tab = i),
      ),
      const SizedBox(height: 16),
      if (bookings.isLoading)
        const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (list.isEmpty)
        EmptyState(
          icon: Icons.event_busy_outlined,
          title: _tab == 0 ? 'Nemate zakazanih termina' : 'Nema prošlih termina',
          message: _tab == 0 ? 'Izaberite tretman i zakažite svoj prvi termin.' : null,
          actionLabel: _tab == 0 ? 'Zakaži termin' : null,
          onAction: () => context.read<NavigationProvider>().openBooking(),
        )
      else
        for (final booking in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: BookingCard(
              booking: booking,
              onCancel: booking.isUpcoming ? () => _cancel(booking) : null,
              onReschedule:
                  booking.isUpcoming ? () => RescheduleSheet.show(context, booking) : null,
            ),
          ),
    ];
  }
}
