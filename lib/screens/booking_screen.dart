import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/booking.dart';
import '../models/salon_service.dart';
import '../models/technician.dart';
import '../models/time_range.dart';
import '../navigation/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/services_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/booking/booking_summary.dart';
import '../widgets/booking/date_strip.dart';
import '../widgets/booking/payment_option_tile.dart';
import '../widgets/booking/paypal_mock_dialog.dart';
import '../widgets/booking/step_card.dart';
import '../widgets/booking/technician_tile.dart';
import '../widgets/booking/time_slot_grid.dart';
import '../widgets/empty_state.dart';
import '../widgets/gold_button.dart';
import '../widgets/section_header.dart';

/// Zakazivanje termina u pet koraka koji se otključavaju jedan po jedan:
/// 1. usluga, 2. tehničar, 3. datum i vreme, 4. napomena, 5. način plaćanja.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _noteController = TextEditingController();

  SalonService? _service;
  Technician? _technician;
  DateTime? _date;
  DateTime? _time;
  PaymentMethod? _payment;

  List<TimeRange> _busy = [];
  bool _loadingSlots = false;
  bool _submitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // ---------- izbor u koracima ----------

  void _selectService(SalonService? service) {
    setState(() {
      _service = service;
      _technician = null;
      _date = null;
      _time = null;
    });
  }

  void _selectTechnician(Technician technician) {
    setState(() {
      _technician = technician;
      _date = null;
      _time = null;
    });
  }

  Future<void> _selectDate(DateTime date) async {
    setState(() {
      _date = date;
      _time = null;
      _loadingSlots = true;
    });
    await _loadTakenSlots();
  }

  Future<void> _loadTakenSlots() async {
    final busy = await context.read<BookingProvider>().busyTimes(_technician!.id, _date!);
    if (!mounted) return;
    setState(() {
      _busy = busy;
      _loadingSlots = false;
    });
  }

  void _reset() {
    _noteController.clear();
    setState(() {
      _service = null;
      _technician = null;
      _date = null;
      _time = null;
      _payment = null;
      _busy = [];
    });
  }

  /// Usluga izabrana sa drugog ekrana (dugme "Zakaži" na kartici usluge).
  void _applyPendingService() {
    final service = context.read<NavigationProvider>().takePendingBookingService();
    if (service != null && mounted) _selectService(service);
  }

  // ---------- potvrda ----------

  Future<bool> _ensureLoggedIn() async {
    if (context.read<AuthProvider>().isLoggedIn) return true;

    final goToLogin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Potrebna je prijava', style: AppTheme.serif(size: 24)),
        content: Text(
          'Da biste zakazali termin, prijavite se ili napravite nalog.',
          style: AppTheme.sans(size: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Odustani')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Prijavi se')),
        ],
      ),
    );
    if (goToLogin != true || !mounted) return false;

    await Navigator.pushNamed(context, AppRoutes.login);
    if (!mounted) return false;
    final auth = context.read<AuthProvider>();
    // administrator se može prijaviti, ali ne zakazuje termine
    return auth.isLoggedIn && !auth.isAdmin;
  }

  Future<void> _confirm() async {
    if (!await _ensureLoggedIn()) return;
    if (!mounted) return;

    var isPaid = false;
    if (_payment == PaymentMethod.paypal) {
      isPaid = await PaypalMockDialog.show(context, amountRsd: _service!.price) ?? false;
      if (!isPaid || !mounted) return;
    }

    final user = context.read<AuthProvider>().user!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _submitting = true);

    try {
      final booking = await context.read<BookingProvider>().createBooking(
            Booking(
              id: '',
              userId: user.id,
              userName: user.name,
              serviceId: _service!.id,
              serviceName: _service!.name,
              technicianId: _technician!.id,
              technicianName: _technician!.name,
              dateTime: _time!,
              durationMin: _service!.durationMin,
              price: _service!.price,
              note: _noteController.text.trim(),
              paymentMethod: _payment!,
              isPaid: isPaid,
            ),
          );
      if (!mounted) return;
      await _showSuccess(booking);
      if (!mounted) return;
      _reset();
      context.read<NavigationProvider>().setTab(AppTab.profile);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
      // osveži zauzete termine, jer je izabrani možda u međuvremenu zauzet
      if (mounted && _date != null && _technician != null) await _loadTakenSlots();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _showSuccess(Booking booking) {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        icon: const Icon(Icons.check_circle_outline, color: AppColors.gold, size: 44),
        title: Text('Termin je zakazan!', style: AppTheme.serif(size: 26)),
        content: Text(
          '${booking.serviceName} kod tehničarke ${booking.technicianName}\n'
          '${Formatters.date(booking.dateTime)} u ${Formatters.time(booking.dateTime)}',
          textAlign: TextAlign.center,
          style: AppTheme.sans(size: 13, color: AppColors.textSecondary, height: 1.6),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('U redu')),
        ],
      ),
    );
  }

  // ---------- prikaz ----------

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<NavigationProvider>();
    if (navigation.hasPendingBookingService) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyPendingService());
    }

    final servicesProvider = context.watch<ServicesProvider>();
    final auth = context.watch<AuthProvider>();
    final isLoggedIn = auth.isLoggedIn;

    // Administrator ne zakazuje termine – on njima upravlja iz admin panela.
    if (auth.isAdmin) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
        children: [
          const SectionHeader(eyebrow: 'Online rezervacija', title: 'Zakaži termin'),
          EmptyState(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Prijavljeni ste kao administrator',
            message: 'Termine zakazuju klijenti. Pregled termina i promenu '
                'statusa imate u admin panelu.',
            actionLabel: 'Admin panel',
            onAction: () => Navigator.pushNamed(context, AppRoutes.adminDashboard),
          ),
        ],
      );
    }

    final step1Done = _service != null;
    final step2Done = _technician != null;
    final step3Done = _time != null;
    final step5Done = _payment != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
      children: [
        const SectionHeader(eyebrow: 'Online rezervacija', title: 'Zakaži termin'),
        const SizedBox(height: 24),

        // 1. Usluga
        StepCard(
          number: 1,
          title: 'Izaberite uslugu',
          isActive: !step1Done,
          isDone: step1Done,
          child: _ServiceDropdown(
            services: servicesProvider.services,
            selected: _service,
            onChanged: _selectService,
          ),
        ),

        // 2. Tehničar
        if (step1Done)
          StepCard(
            number: 2,
            title: 'Izaberite tehničara',
            isActive: !step2Done,
            isDone: step2Done,
            child: Column(
              children: [
                for (final t in servicesProvider.techniciansFor(_service!.category))
                  TechnicianTile(
                    technician: t,
                    selected: _technician?.id == t.id,
                    onTap: () => _selectTechnician(t),
                  ),
              ],
            ),
          ),

        // 3. Datum i vreme
        if (step2Done)
          StepCard(
            number: 3,
            title: 'Datum i vreme',
            isActive: !step3Done,
            isDone: step3Done,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DateStrip(selected: _date, onSelected: _selectDate),
                if (_date != null) ...[
                  const SizedBox(height: 18),
                  Text(
                    'Slobodni termini – ${Formatters.date(_date!)}',
                    style: AppTheme.sans(size: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  TimeSlotGrid(
                    day: _date!,
                    busy: _busy,
                    durationMin: _service!.durationMin,
                    selected: _time,
                    isLoading: _loadingSlots,
                    onSelected: (slot) => setState(() => _time = slot),
                  ),
                ],
              ],
            ),
          ),

        // 4. Napomena i 5. Plaćanje
        if (step3Done) ...[
          StepCard(
            number: 4,
            title: 'Napomena (opciono)',
            child: TextField(
              controller: _noteController,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              style: AppTheme.sans(),
              decoration: const InputDecoration(hintText: 'Posebni zahtevi, alergije...'),
            ),
          ),
          StepCard(
            number: 5,
            title: 'Način plaćanja',
            isActive: !step5Done,
            isDone: step5Done,
            child: Row(
              children: [
                Expanded(
                  child: PaymentOptionTile(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'PayPal',
                    subtitle: 'Kartica ili PayPal nalog',
                    selected: _payment == PaymentMethod.paypal,
                    onTap: () => setState(() => _payment = PaymentMethod.paypal),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PaymentOptionTile(
                    icon: Icons.payments_outlined,
                    title: 'Uživo',
                    subtitle: 'Plaćanje pri dolasku',
                    selected: _payment == PaymentMethod.uzivo,
                    onTap: () => setState(() => _payment = PaymentMethod.uzivo),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Rezime i potvrda
        if (step5Done) ...[
          BookingSummary(
            rows: [
              ('Usluga', _service!.name),
              ('Tehničar', _technician!.name),
              ('Datum', Formatters.date(_time!)),
              (
                'Vreme',
                '${Formatters.time(_time!)} – '
                    '${Formatters.time(_time!.add(Duration(minutes: _service!.durationMin)))}',
              ),
              ('Plaćanje', _payment!.label),
              if (_noteController.text.trim().isNotEmpty) ('Napomena', _noteController.text.trim()),
            ],
            total: Formatters.price(_service!.price),
          ),
          const SizedBox(height: 20),
          GoldButton(
            label: _payment == PaymentMethod.paypal ? 'Plati i zakaži' : 'Potvrdi rezervaciju',
            isLoading: _submitting,
            onPressed: _confirm,
          ),
        ],

        if (!isLoggedIn) ...[
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text('Nemate nalog? ', style: AppTheme.sans(size: 12, color: AppColors.textMuted)),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.register),
                child: Text('Registrujte se', style: AppTheme.sans(size: 12, color: AppColors.gold)),
              ),
              Text(' za lakše praćenje termina.',
                  style: AppTheme.sans(size: 12, color: AppColors.textMuted)),
            ],
          ),
        ],
      ],
    );
  }
}

/// Padajuća lista svih usluga (prvi korak).
class _ServiceDropdown extends StatelessWidget {
  const _ServiceDropdown({
    required this.services,
    required this.selected,
    required this.onChanged,
  });

  final List<SalonService> services;
  final SalonService? selected;
  final ValueChanged<SalonService?> onChanged;

  @override
  Widget build(BuildContext context) {
    final selectedId = services.any((s) => s.id == selected?.id) ? selected?.id : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border.all(color: AppColors.goldDark),
        borderRadius: BorderRadius.circular(2),
      ),
      child: DropdownButton<String>(
        value: selectedId,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        dropdownColor: AppColors.surfaceLight,
        iconEnabledColor: AppColors.gold,
        hint: Text('— Izaberite uslugu —', style: AppTheme.sans(size: 13)),
        items: [
          for (final s in services)
            DropdownMenuItem(
              value: s.id,
              child: Text(
                '${s.name} · ${Formatters.price(s.price)}',
                overflow: TextOverflow.ellipsis,
                style: AppTheme.sans(size: 13),
              ),
            ),
        ],
        onChanged: (id) => onChanged(services.firstWhere((s) => s.id == id)),
      ),
    );
  }
}
