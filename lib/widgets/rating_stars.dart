import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Prikaz ocene zvezdicama. Ako je zadat [onChanged], zvezdice su
/// klikabilne i widget služi za izbor ocene (forma za recenziju).
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 14,
    this.reviewCount,
    this.onChanged,
  });

  final double rating;
  final double size;
  final int? reviewCount;
  final ValueChanged<int>? onChanged;

  IconData _iconFor(int index) {
    if (rating >= index + 1) return Icons.star_rounded;
    if (rating >= index + 0.5) return Icons.star_half_rounded;
    return Icons.star_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(i + 1),
            child: Padding(
              padding: EdgeInsets.only(right: onChanged == null ? 1 : 6),
              child: Icon(_iconFor(i), size: size, color: AppColors.gold),
            ),
          ),
        if (reviewCount != null) ...[
          const SizedBox(width: 6),
          Text(
            '($reviewCount)',
            style: AppTheme.sans(size: size * 0.8, color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}
