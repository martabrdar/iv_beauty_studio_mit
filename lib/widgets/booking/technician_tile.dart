import 'package:flutter/material.dart';

import '../../models/technician.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Izbor tehničara u drugom koraku zakazivanja.
class TechnicianTile extends StatelessWidget {
  const TechnicianTile({
    super.key,
    required this.technician,
    required this.selected,
    required this.onTap,
  });

  final Technician technician;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? AppColors.gold.withAlpha(20) : AppColors.surfaceLight,
            border: Border.all(color: selected ? AppColors.gold : AppColors.border),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.background,
                child: Text(technician.name[0], style: AppTheme.serif(size: 20, color: AppColors.gold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(technician.name, style: AppTheme.sans(size: 14, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      technician.categories.join(' · '),
                      style: AppTheme.sans(size: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.gold : AppColors.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
