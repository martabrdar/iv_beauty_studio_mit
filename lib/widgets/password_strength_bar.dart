import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';

/// Indikator jačine lozinke ispod polja na formi za registraciju.
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.password});

  final String password;

  static const _labels = ['Veoma slaba', 'Slaba', 'Srednja', 'Dobra', 'Jaka'];
  static const _colors = [
    AppColors.error,
    AppColors.error,
    AppColors.warning,
    AppColors.goldLight,
    AppColors.success,
  ];

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final score = Validators.passwordStrength(password);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.only(right: 4),
                color: i < score ? _colors[score] : AppColors.border,
              ),
            ),
          const SizedBox(width: 8),
          Text(_labels[score], style: AppTheme.sans(size: 11, color: _colors[score])),
        ],
      ),
    );
  }
}
