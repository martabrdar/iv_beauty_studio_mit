import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/navigation_provider.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/brand_logo.dart';
import 'booking_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'services_screen.dart';

/// Glavni okvir aplikacije: zaglavlje sa logom + donja navigacija.
/// IndexedStack čuva stanje svakog taba pri prebacivanju.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<NavigationProvider>();

    return Scaffold(
      appBar: AppBar(title: const BrandLogo()),
      body: IndexedStack(
        index: navigation.currentTab,
        children: const [
          HomeScreen(),
          ServicesScreen(),
          BookingScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: navigation.currentTab,
        onTap: navigation.setTab,
      ),
    );
  }
}
