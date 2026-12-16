import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking.dart';
import '../../models/time_range.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../error_banner.dart';
import '../gold_button.dart';
import 'date_strip.dart';
import 'time_slot_grid.dart';

/// Donji panel za izmenu termina: novi datum i vreme kod istog tehničara.
class RescheduleSheet extends StatefulWidget {
  const RescheduleSheet({super.key, required this.booking});

  final Booking booking;

  static Future<void> show(BuildContext context, Booking booking) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (_) => RescheduleSheet(booking: booking),
    );
  }

  @override
  State<RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<RescheduleSheet> {
  DateTime? _date;
  DateTime? _time;
  List<TimeRange> _busy = [];
  bool _loadingSlots = false;
  bool _saving = false;
  String? _error;

  Future<void> _selectDate(DateTime date) async {
    setState(() {
      _date = date;
      _time = null;
      _loadingSlots = true;
    });
    // sopstveni (trenutni) termin ne računamo kao zauzet
    final busy = await context.read<BookingProvider>().busyTimes(
          widget.booking.technicianId,
          date,
          ignoreBookingId: widget.booking.id,
        );
    if (!mounted) return;
    setState(() {
      _busy = busy;
      _loadingSlots = false;
    });
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<BookingProvider>().rescheduleBooking(widget.booking.id, _time!);
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(const SnackBar(content: Text('Termin je uspešno izmenjen.')));
    } catch (e) {
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('IZMENA TERMINA', style: AppTheme.eyebrow(size: 10)),
            const SizedBox(height: 4),
            Text(widget.booking.serviceName, style: AppTheme.serif(size: 26)),
            const SizedBox(height: 4),
            Text(
              'Trenutno: ${Formatters.date(widget.booking.dateTime)} u '
              '${Formatters.time(widget.booking.dateTime)} · ${widget.booking.technicianName}',
              style: AppTheme.sans(size: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            if (_error != null) ...[
              ErrorBanner(message: _error!),
              const SizedBox(height: 16),
            ],
            DateStrip(selected: _date, onSelected: _selectDate),
            if (_date != null) ...[
              const SizedBox(height: 16),
              TimeSlotGrid(
                day: _date!,
                busy: _busy,
                durationMin: widget.booking.durationMin,
                selected: _time,
                isLoading: _loadingSlots,
                onSelected: (slot) => setState(() => _time = slot),
              ),
            ],
            const SizedBox(height: 24),
            GoldButton(
              label: 'Sačuvaj izmenu',
              isLoading: _saving,
              onPressed: _time == null ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
