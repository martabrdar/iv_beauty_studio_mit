import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Privremeni ekran
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Usluge', style: AppTheme.serif(size: 28)));
  }
}
