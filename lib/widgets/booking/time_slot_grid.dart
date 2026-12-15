import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// Mreža vremenskih termina za izabrani dan.
/// Zauzeti i već prošli termini su precrtani i ne mogu se izabrati.
class TimeSlotGrid extends StatelessWidget {
  const TimeSlotGrid({
    super.key,
    required this.day,
    required this.taken,
    required this.selected,
    required this.onSelected,
    this.isLoading = false,
  });

  final DateTime day;
  final List<DateTime> taken;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;
  final bool isLoading;

  /// Radno vreme: radnim danima 09–19h, subotom 09–15h (termini na sat).
  static List<DateTime> slotsFor(DateTime day) {
    final lastStart = day.weekday == DateTime.saturday ? 14 : 18;
    return [
      for (var hour = 9; hour <= lastStart; hour++)
        DateTime(day.year, day.month, day.day, hour),
    ];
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
    final slots = slotsFor(day);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final slot in slots)
          _SlotChip(
            label: Formatters.time(slot),
            selected: selected == slot,
            disabled: slot.isBefore(now) || taken.any((t) => t.isAtSameMomentAs(slot)),
            onTap: () => onSelected(slot),
          ),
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
