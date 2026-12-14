import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Privremeni ekran
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Profil', style: AppTheme.serif(size: 28)));
  }
}
