import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/technician.dart';
import '../navigation/app_routes.dart';
import '../providers/navigation_provider.dart';
import '../providers/services_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/gold_button.dart';
import '../widgets/section_header.dart';
import '../widgets/service_card.dart';

/// Početna strana: hero sekcija, istaknuti tretmani, statistika i tehničari.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.watch<ServicesProvider>();
    final navigation = context.read<NavigationProvider>();

    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: services.loadAll,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _Hero(
            onServices: () => navigation.setTab(AppTab.services),
            onBooking: () => navigation.openBooking(),
          ),
          const SizedBox(height: 36),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(eyebrow: 'Naše usluge', title: 'Istaknuti tretmani', center: true),
          ),
          const SizedBox(height: 20),
          if (services.isLoading && services.services.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            SizedBox(
              height: 300,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: services.featuredServices.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final service = services.featuredServices[index];
                  return SizedBox(
                    width: 220,
                    child: ServiceCard(
                      service: service,
                      compact: true,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.serviceDetail,
                        arguments: service.id,
                      ),
                      onBook: () => navigation.openBooking(service),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 20),
          Center(
            child: GoldButton(
              label: 'Sve usluge  →',
              outlined: true,
              expanded: false,
              compact: true,
              onPressed: () => navigation.setTab(AppTab.services),
            ),
          ),
          const SizedBox(height: 36),
          const _StatsRow(),
          const SizedBox(height: 36),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(eyebrow: 'Naš tim', title: 'Tehničari', center: true),
          ),
          const SizedBox(height: 16),
          for (final technician in services.technicians)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: _TechnicianCard(technician: technician),
            ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onServices, required this.onBooking});

  final VoidCallback onServices;
  final VoidCallback onBooking;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topCenter,
          radius: 1.2,
          colors: [Color(0xFF1E1A12), AppColors.background],
        ),
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Text('DOBRODOŠLI U', style: AppTheme.eyebrow(color: AppColors.textSecondary, size: 11)),
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: 'IV ', style: AppTheme.serif(size: 44)),
              TextSpan(
                text: 'beauty',
                style: AppTheme.serif(size: 44, color: AppColors.gold, style: FontStyle.italic),
              ),
              TextSpan(text: ' studio', style: AppTheme.serif(size: 44)),
            ]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Container(width: 48, height: 1, color: AppColors.gold),
          const SizedBox(height: 18),
          Text(
            'Profesionalni tretmani manikira, pedikira i spray tana u opuštenoj i '
            'elegantnoj atmosferi. Vaša lepota je naša strast.',
            textAlign: TextAlign.center,
            style: AppTheme.sans(size: 13, color: AppColors.textSecondary, height: 1.6),
          ),
          const SizedBox(height: 28),
          GoldButton(label: 'Pogledaj usluge', onPressed: onServices),
          const SizedBox(height: 12),
          GoldButton(label: 'Zakaži termin', outlined: true, onPressed: onBooking),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  static const _stats = [
    ('200+', 'Zadovoljnih\nklijenata'),
    ('6+', 'Godine\niskustva'),
    ('100%', 'Prirodni\npreparati'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          for (final (value, label) in _stats)
            Expanded(
              child: Column(
                children: [
                  Text(value, style: AppTheme.serif(size: 30, color: AppColors.gold)),
                  const SizedBox(height: 6),
                  Text(
                    label.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: AppTheme.eyebrow(color: AppColors.textMuted, size: 8.5),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TechnicianCard extends StatelessWidget {
  const _TechnicianCard({required this.technician});

  final Technician technician;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.surfaceLight,
            child: Text(
              technician.name[0],
              style: AppTheme.serif(size: 24, color: AppColors.gold),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(technician.name, style: AppTheme.serif(size: 20)),
                const SizedBox(height: 2),
                Text(
                  technician.categories.join(' · ').toUpperCase(),
                  style: AppTheme.eyebrow(size: 9),
                ),
                if (technician.bio.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    technician.bio,
                    style: AppTheme.sans(size: 12, color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
