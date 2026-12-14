import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem(this.icon, this.activeIcon, this.label);
}

/// Prilagođena donja navigacija: Početna, Usluge, Zakaži, Profil
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItem> _items = [
    _NavItem(Icons.home_outlined, Icons.home, 'Početna'),
    _NavItem(Icons.spa_outlined, Icons.spa, 'Usluge'),
    _NavItem(Icons.calendar_month_outlined, Icons.calendar_month, 'Zakaži'),
    _NavItem(Icons.person_outline, Icons.person, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(child: _buildItem(_items[i], i == currentIndex, () => onTap(i))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(_NavItem item, bool active, VoidCallback onPressed) {
    final color = active ? AppColors.gold : AppColors.textMuted;

    return InkWell(
      onTap: onPressed,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2,
            width: active ? 22 : 0,
            margin: const EdgeInsets.only(bottom: 6),
            color: AppColors.gold,
          ),
          Icon(active ? item.activeIcon : item.icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            item.label.toUpperCase(),
            style: AppTheme.sans(size: 9, letterSpacing: 1.4, weight: FontWeight.w500, color: color),
          ),
        ],
      ),
    );
  }
}
