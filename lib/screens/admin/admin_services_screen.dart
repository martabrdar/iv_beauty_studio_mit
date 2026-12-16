import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/salon_service.dart';
import '../../navigation/app_routes.dart';
import '../../providers/services_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/admin/admin_guard.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';

/// Upravljanje uslugama: lista sa izmenom i brisanjem + dodavanje nove usluge.
class AdminServicesScreen extends StatelessWidget {
  const AdminServicesScreen({super.key});

  Future<void> _delete(BuildContext context, SalonService service) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Obrisati uslugu?', style: AppTheme.serif(size: 24)),
        content: Text(
          'Usluga "${service.name}" biće trajno uklonjena iz ponude.',
          style: AppTheme.sans(size: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Odustani')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Obriši')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<ServicesProvider>().deleteService(service.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Usluga je obrisana.')));
  }

  @override
  Widget build(BuildContext context) {
    final services = context.watch<ServicesProvider>().services;

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: const Text('Usluge')),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.background,
          icon: const Icon(Icons.add),
          label: Text('NOVA USLUGA',
              style: AppTheme.sans(size: 12, weight: FontWeight.w600, letterSpacing: 1.5,
                  color: AppColors.background)),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.serviceForm),
        ),
        body: services.isEmpty
            ? const EmptyState(icon: Icons.spa_outlined, title: 'Nema usluga')
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                itemCount: services.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final service = services[index];
                  return AppCard(
                    padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(service.category.toUpperCase(),
                                  style: AppTheme.eyebrow(size: 9)),
                              const SizedBox(height: 2),
                              Text(service.name, style: AppTheme.serif(size: 19)),
                              const SizedBox(height: 2),
                              Text(
                                '${Formatters.price(service.price)} · ${service.durationMin} min'
                                '${service.featured ? ' · istaknuta' : ''}',
                                style: AppTheme.sans(size: 12, color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Izmeni',
                          icon: const Icon(Icons.edit_outlined, color: AppColors.gold, size: 20),
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRoutes.serviceForm,
                            arguments: service,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Obriši',
                          icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                          onPressed: () => _delete(context, service),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
