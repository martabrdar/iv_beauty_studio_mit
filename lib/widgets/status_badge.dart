import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Oznaka statusa termina: Zakazan, Potvrđen, Završen, Otkazan.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BookingStatus status;

  Color get _color {
    switch (status) {
      case BookingStatus.zakazano:
        return AppColors.gold;
      case BookingStatus.potvrdjeno:
        return AppColors.info;
      case BookingStatus.zavrseno:
        return AppColors.success;
      case BookingStatus.otkazano:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withAlpha(25),
        border: Border.all(color: _color.withAlpha(150)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: AppTheme.sans(size: 9.5, weight: FontWeight.w600, letterSpacing: 1.5, color: _color),
      ),
    );
  }
}
