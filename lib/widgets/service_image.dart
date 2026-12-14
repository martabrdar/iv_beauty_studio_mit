import 'package:flutter/material.dart';

import '../models/salon_service.dart';
import '../theme/app_colors.dart';

class ServiceImage extends StatelessWidget {
  const ServiceImage({super.key, required this.service, this.height = 150});

  final SalonService service;
  final double height;

  static IconData iconFor(String category) {
    switch (category) {
      case ServiceCategory.pedikir:
        return Icons.spa_outlined;
      case ServiceCategory.sprayTan:
        return Icons.wb_sunny_outlined;
      default:
        return Icons.back_hand_outlined;
    }
  }

  Widget _placeholder() {
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A2418), AppColors.surfaceLight, Color(0xFF121212)],
        ),
      ),
      child: Icon(iconFor(service.category), size: height * 0.32, color: AppColors.goldDark),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (service.imageUrl.isEmpty) return _placeholder();

    return Image.network(
      service.imageUrl,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }
}
