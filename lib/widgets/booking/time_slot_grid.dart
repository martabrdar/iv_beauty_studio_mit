import 'package:flutter/material.dart';

import '../../models/time_range.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// Mreža vremenskih termina za izabrani dan.
///
/// Termini počinju na svakih 30 minuta. Termin je nedostupan (precrtan) ako
/// je već prošao, ako se usluga ne bi završila do kraja radnog vremena, ili
/// ako bi se preklopila sa zauzetim vremenom tehničarke. Tako usluga od
/// 90 minuta zauzima i naredne polusatne termine.
class TimeSlotGrid extends StatelessWidget {
  const TimeSlotGrid({
    super.key,
    required this.day,
    required this.busy,
    required this.durationMin,
    required this.selected,
    required this.onSelected,
    this.isLoading = false,
  });

  final DateTime day;
  final List<TimeRange> busy;
  final int durationMin;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;
  final bool isLoading;

  static const int openingHour = 9;
  static const int slotStepMin = 30;

  /// Radno vreme: radnim danima 09–19h, subotom 09–15h.
  static int closingHour(DateTime day) => day.weekday == DateTime.saturday ? 15 : 19;

  /// Svi početni termini u kojima usluga datog trajanja može da se završi do zatvaranja.
  static List<DateTime> slotsFor(DateTime day, int durationMin) {
    final closing = DateTime(day.year, day.month, day.day, closingHour(day));
    final slots = <DateTime>[];
    var slot = DateTime(day.year, day.month, day.day, openingHour);
    while (!slot.add(Duration(minutes: durationMin)).isAfter(closing)) {
      slots.add(slot);
      slot = slot.add(const Duration(minutes: slotStepMin));
    }
    return slots;
  }

  bool _isAvailable(DateTime slot, DateTime now) {
    if (slot.isBefore(now)) return false;
    final end = slot.add(Duration(minutes: durationMin));
    return !busy.any((range) => range.overlaps(slot, end));
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final now = DateTime.now();
    final slots = slotsFor(day, durationMin);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final slot in slots)
              _SlotChip(
                label: Formatters.time(slot),
                selected: selected == slot,
                disabled: !_isAvailable(slot, now),
                onTap: () => onSelected(slot),
              ),
          ],
        ),
        if (selected != null) ...[
          const SizedBox(height: 12),
          Text(
            'Trajanje: $durationMin min · '
            '${Formatters.time(selected!)} – '
            '${Formatters.time(selected!.add(Duration(minutes: durationMin)))}',
            style: AppTheme.sans(size: 12, color: AppColors.goldLight),
          ),
        ],
      ],
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.label,
    required this.selected,
    required this.disabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color textColor;
    if (selected) {
      textColor = AppColors.background;
    } else if (disabled) {
      textColor = AppColors.textMuted.withAlpha(110);
    } else {
      textColor = AppColors.textPrimary;
    }

    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        width: 74,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.gold : AppColors.surfaceLight,
          border: Border.all(color: selected ? AppColors.gold : AppColors.border),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(
          label,
          style: AppTheme.sans(size: 13, weight: FontWeight.w500, color: textColor).copyWith(
            decoration: disabled ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }
}
