import 'package:flutter/material.dart';

import '../models/review.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'rating_stars.dart';

/// Jedna recenzija: ime, ocena, datum i komentar.
/// Ako je zadat [onDelete], prikazuje se dugme za brisanje (vlasnik ili admin).
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review, this.onDelete});

  final Review review;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.surfaceLight,
                child: Text(
                  review.userName.isEmpty ? '?' : review.userName[0],
                  style: AppTheme.sans(size: 13, color: AppColors.gold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.userName, style: AppTheme.sans(size: 13, weight: FontWeight.w600)),
                    Text(
                      Formatters.date(review.createdAt),
                      style: AppTheme.sans(size: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              RatingStars(rating: review.rating.toDouble(), size: 13),
              if (onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.textMuted),
                  tooltip: 'Obriši recenziju',
                  onPressed: onDelete,
                ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              review.comment,
              style: AppTheme.sans(size: 13, color: AppColors.textSecondary, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
