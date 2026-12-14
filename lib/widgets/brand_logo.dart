import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Logo "IV beauty studio"
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'IV ',
            style: AppTheme.serif(size: size, color: AppColors.gold, style: FontStyle.italic),
          ),
          TextSpan(text: 'beauty studio', style: AppTheme.serif(size: size)),
        ],
      ),
    );
  }
}
