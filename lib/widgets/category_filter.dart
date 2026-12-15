import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Horizontalni filter kategorija: Sve, Manikir, Pedikir, Spray Tan.
class CategoryFilter extends StatelessWidget {
  const CategoryFilter({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final active = category == selected;

          return GestureDetector(
            onTap: () => onSelected(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.gold : Colors.transparent,
                border: Border.all(color: active ? AppColors.gold : AppColors.border),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                category.toUpperCase(),
                style: AppTheme.sans(
                  size: 10.5,
                  weight: FontWeight.w600,
                  letterSpacing: 1.6,
                  color: active ? AppColors.background : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
