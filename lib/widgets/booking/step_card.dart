import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../app_card.dart';

/// Numerisani korak u procesu zakazivanja
/// Aktivan korak ima zlatni okvir, završen korak ima kvačicu.
class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    required this.number,
    required this.title,
    required this.child,
    this.isActive = false,
    this.isDone = false,
  });

  final int number;
  final String title;
  final Widget child;
  final bool isActive;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        highlighted: isActive,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? AppColors.gold : Colors.transparent,
                    border: Border.all(color: isDone ? AppColors.gold : AppColors.textMuted),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 14, color: AppColors.background)
                      : Text('$number', style: AppTheme.sans(size: 11, color: AppColors.textSecondary)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: AppTheme.eyebrow(
                      size: 10.5,
                      color: isActive ? AppColors.gold : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}
