import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Dekorativna linija sa zlatnom zvezdicom u sredini
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key, this.verticalPadding = 20});

  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: const Row(
        children: [
          Expanded(child: Divider(color: AppColors.border, height: 1)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Text('✦', style: TextStyle(color: AppColors.gold, fontSize: 12)),
          ),
          Expanded(child: Divider(color: AppColors.border, height: 1)),
        ],
      ),
    );
  }
}
