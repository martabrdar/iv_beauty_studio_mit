import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Dugme za izbor načina plaćanja (PayPal ili uživo pri dolasku).
class PaymentOptionTile extends StatelessWidget {
  const PaymentOptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.background : AppColors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold : AppColors.surfaceLight,
          border: Border.all(color: selected ? AppColors.gold : AppColors.border),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? AppColors.background : AppColors.gold, size: 26),
            const SizedBox(height: 8),
            Text(title, style: AppTheme.sans(size: 13, weight: FontWeight.w600, color: foreground)),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTheme.sans(
                size: 10.5,
                color: selected ? AppColors.background.withAlpha(180) : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
