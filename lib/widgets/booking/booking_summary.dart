import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Rezime rezervacije pre potvrde: lista naziv–vrednost i ukupna cena.
class BookingSummary extends StatelessWidget {
  const BookingSummary({super.key, required this.rows, required this.total});

  final List<(String, String)> rows;
  final String total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.gold.withAlpha(12),
        border: Border.all(color: AppColors.goldDark),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('REZIME REZERVACIJE', style: AppTheme.eyebrow(size: 10)),
          const SizedBox(height: 14),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(label, style: AppTheme.sans(size: 12.5, color: AppColors.textMuted)),
                  ),
                  Expanded(child: Text(value, style: AppTheme.sans(size: 13))),
                ],
              ),
            ),
          const Divider(color: AppColors.border, height: 20),
          Row(
            children: [
              Text('Ukupno', style: AppTheme.serif(size: 20)),
              const Spacer(),
              Text(total, style: AppTheme.serif(size: 22, color: AppColors.gold, weight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
