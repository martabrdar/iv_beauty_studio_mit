import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Glavno dugme aplikacije – puno zlatno ili sa zlatnim okvirom.
class GoldButton extends StatelessWidget {
  const GoldButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.outlined = false,
    this.expanded = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool outlined;
  final bool expanded;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final foreground = outlined ? AppColors.gold : AppColors.background;

    final content = isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 14 : 16, color: foreground),
                const SizedBox(width: 8),
              ],
              Text(
                label.toUpperCase(),
                style: AppTheme.sans(
                  size: compact ? 10.5 : 12,
                  weight: FontWeight.w600,
                  letterSpacing: 2,
                  color: foreground,
                ),
              ),
            ],
          );

    return Opacity(
      opacity: enabled || isLoading ? 1 : 0.45,
      child: Material(
        color: outlined ? Colors.transparent : AppColors.gold,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
          side: outlined ? const BorderSide(color: AppColors.gold) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          splashColor: AppColors.goldLight.withAlpha(60),
          child: Container(
            height: compact ? 38 : 50,
            width: expanded ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            child: content,
          ),
        ),
      ),
    );
  }
}
