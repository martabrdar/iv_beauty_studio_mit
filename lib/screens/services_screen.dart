import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/salon_service.dart';
import '../navigation/app_routes.dart';
import '../providers/navigation_provider.dart';
import '../providers/services_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/category_filter.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/service_card.dart';

/// Pregled svih usluga sa filtriranjem po kategorijama.
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServicesProvider>();
    final navigation = context.read<NavigationProvider>();
    final services = provider.filteredServices;

    return RefreshIndicator(
      color: AppColors.gold,
      onRefresh: provider.loadAll,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 28, 20, 20),
              child: SectionHeader(
                eyebrow: 'Ponuda',
                title: 'Naše usluge',
                subtitle: 'Izaberite tretman i zakažite termin u nekoliko koraka.',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: CategoryFilter(
              categories: const [ServicesProvider.allCategories, ...ServiceCategory.all],
              selected: provider.selectedCategory,
              onSelected: provider.selectCategory,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
          if (provider.isLoading && provider.services.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.error != null && provider.services.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.wifi_off_outlined,
                title: 'Greška pri učitavanju',
                message: provider.error,
                actionLabel: 'Pokušaj ponovo',
                onAction: provider.loadAll,
              ),
            )
          else if (services.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.search_off_outlined,
                title: 'Nema usluga',
                message: 'Trenutno nema usluga u ovoj kategoriji.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverList.separated(
                itemCount: services.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final service = services[index];
                  return ServiceCard(
                    service: service,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.serviceDetail,
                      arguments: service.id,
                    ),
                    onBook: () => navigation.openBooking(service),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
