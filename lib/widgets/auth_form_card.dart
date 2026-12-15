import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_card.dart';
import 'ornament_divider.dart';

/// Zajednički okvir za ekrane prijave i registracije
class AuthFormCard extends StatelessWidget {
  const AuthFormCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppTheme.serif(size: 34)),
            const SizedBox(height: 4),
            Text(subtitle.toUpperCase(), style: AppTheme.eyebrow(size: 10.5)),
            const OrnamentDivider(verticalPadding: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}
