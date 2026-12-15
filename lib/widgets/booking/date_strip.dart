import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// Horizontalni kalendar za naredne dana (nedeljom salon ne radi).
class DateStrip extends StatelessWidget {
  const DateStrip({
    super.key,
    required this.selected,
    required this.onSelected,
    this.days = 21,
  });

  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;
  final int days;

  /// Radni dani počevši od danas.
  static List<DateTime> workingDays(int count) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(count, (i) => DateTime(today.year, today.month, today.day + i))
        .where((d) => d.weekday != DateTime.sunday)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final dates = workingDays(days);

    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final date = dates[index];
          final active = selected != null && Formatters.isSameDay(selected!, date);

          return GestureDetector(
            onTap: () => onSelected(date),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 58,
              decoration: BoxDecoration(
                color: active ? AppColors.gold : AppColors.surfaceLight,
                border: Border.all(color: active ? AppColors.gold : AppColors.border),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Formatters.dayShort(date).toUpperCase(),
                    style: AppTheme.sans(
                      size: 10,
                      letterSpacing: 1.2,
                      color: active ? AppColors.background : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: AppTheme.serif(
                      size: 24,
                      weight: FontWeight.w600,
                      color: active ? AppColors.background : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    Formatters.monthShort(date),
                    style: AppTheme.sans(
                      size: 10,
                      color: active ? AppColors.background : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
