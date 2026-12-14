import 'package:flutter/material.dart';

import '../models/salon_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'gold_button.dart';
import 'rating_stars.dart';
import 'service_image.dart';

/// Kartica usluge: slika, kategorija, naziv, ocena, cena i dugme "Zakaži".
/// [compact] je manja verzija za horizontalnu listu na početnoj strani.
class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.service,
    this.onTap,
    this.onBook,
    this.compact = false,
  });

  final SalonService service;
  final VoidCallback? onTap;
  final VoidCallback? onBook;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ServiceImage(service: service, height: compact ? 110 : 160),
            Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.category.toUpperCase(), style: AppTheme.eyebrow(size: 9.5)),
                  const SizedBox(height: 4),
                  Text(
                    service.name,
                    maxLines: compact ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.serif(size: compact ? 19 : 22),
                  ),
                  const SizedBox(height: 6),
                  RatingStars(
                    rating: service.rating,
                    size: compact ? 12 : 14,
                    reviewCount: service.numReviews,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        Formatters.price(service.price),
                        style: AppTheme.sans(
                          size: compact ? 13 : 15,
                          weight: FontWeight.w600,
                          color: AppColors.goldLight,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.schedule, size: 13, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        '${service.durationMin} min',
                        style: AppTheme.sans(size: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  if (onBook != null) ...[
                    const SizedBox(height: 12),
                    GoldButton(label: 'Zakaži', onPressed: onBook, compact: true, outlined: compact),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
