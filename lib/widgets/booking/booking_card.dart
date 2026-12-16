import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../app_card.dart';
import '../gold_button.dart';
import '../status_badge.dart';

/// Kartica termina: usluga, tehničar, datum, vreme, cena i status.
/// Akcije (izmena / otkazivanje) se prikazuju samo ako su prosleđene.
class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    this.showClient = false,
    this.onCancel,
    this.onReschedule,
    this.trailing,
  });

  final Booking booking;
  final bool showClient; // admin vidi i ime klijenta
  final VoidCallback? onCancel;
  final VoidCallback? onReschedule;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(booking.serviceName, style: AppTheme.serif(size: 22)),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: booking.status),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          if (showClient) _row(Icons.person_outline, booking.userName),
          _row(Icons.face_retouching_natural_outlined, 'Tehničar: ${booking.technicianName}'),
          _row(Icons.calendar_today_outlined, Formatters.date(booking.dateTime)),
          _row(
            Icons.schedule,
            '${Formatters.time(booking.dateTime)} – ${Formatters.time(booking.endTime)}',
          ),
          Row(
            children: [
              const Icon(Icons.payments_outlined, size: 15, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Text(
                Formatters.price(booking.price),
                style: AppTheme.sans(size: 13, weight: FontWeight.w600, color: AppColors.goldLight),
              ),
              const SizedBox(width: 8),
              Text(
                '· ${booking.paymentMethod.label}${booking.isPaid ? ' (plaćeno)' : ''}',
                style: AppTheme.sans(size: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          if (booking.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '„${booking.note}“',
              style: AppTheme.sans(size: 12, color: AppColors.textSecondary)
                  .copyWith(fontStyle: FontStyle.italic),
            ),
          ],
          if (onCancel != null || onReschedule != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (onReschedule != null)
                  Expanded(
                    child: GoldButton(
                      label: 'Izmeni',
                      icon: Icons.edit_calendar_outlined,
                      outlined: true,
                      compact: true,
                      onPressed: onReschedule,
                    ),
                  ),
                if (onReschedule != null && onCancel != null) const SizedBox(width: 10),
                if (onCancel != null)
                  Expanded(
                    child: GoldButton(
                      label: 'Otkaži',
                      icon: Icons.close,
                      outlined: true,
                      compact: true,
                      onPressed: onCancel,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: AppTheme.sans(size: 13, color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
