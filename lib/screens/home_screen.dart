import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Privremeni ekran
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Početna', style: AppTheme.serif(size: 28)));
  }
}
