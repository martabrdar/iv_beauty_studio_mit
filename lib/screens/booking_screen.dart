import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Privremeni ekran
class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Zakazivanje termina', style: AppTheme.serif(size: 28)));
  }
}
