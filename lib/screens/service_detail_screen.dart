import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/review.dart';
import '../models/salon_service.dart';
import '../navigation/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/services_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/gold_button.dart';
import '../widgets/ornament_divider.dart';
import '../widgets/rating_stars.dart';
import '../widgets/review_form_sheet.dart';
import '../widgets/review_tile.dart';
import '../widgets/service_image.dart';

/// Detalji usluge: opis, cena, tehničari, zakazivanje i recenzije.
class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  bool _loadingReviews = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    await context.read<ServicesProvider>().loadReviews(widget.serviceId);
    if (mounted) setState(() => _loadingReviews = false);
  }

  void _book(SalonService service) {
    Navigator.popUntil(context, (route) => route.isFirst);
    context.read<NavigationProvider>().openBooking(service);
  }

  Future<void> _deleteReview(Review review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Obrisati recenziju?', style: AppTheme.serif(size: 22)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Ne')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Obriši')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<ServicesProvider>().deleteReview(review);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServicesProvider>();
    final auth = context.watch<AuthProvider>();
    final service = provider.serviceById(widget.serviceId);

    if (service == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.search_off, title: 'Usluga nije pronađena'),
      );
    }

    final reviews = provider.reviewsFor(service.id);
    final technicians = provider.techniciansFor(service.category);
    final alreadyReviewed = reviews.any((r) => r.userId == auth.user?.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 240,
            flexibleSpace: FlexibleSpaceBar(
              background: ServiceImage(service: service, height: 300),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            sliver: SliverList.list(
              children: [
                Text(service.category.toUpperCase(), style: AppTheme.eyebrow(size: 10)),
                const SizedBox(height: 6),
                Text(service.name, style: AppTheme.serif(size: 34)),
                const SizedBox(height: 8),
                RatingStars(rating: service.rating, size: 16, reviewCount: service.numReviews),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _InfoChip(icon: Icons.payments_outlined, text: Formatters.price(service.price)),
                    const SizedBox(width: 10),
                    _InfoChip(icon: Icons.schedule, text: '${service.durationMin} min'),
                  ],
                ),
                const OrnamentDivider(),
                Text('OPIS', style: AppTheme.eyebrow(color: AppColors.textMuted, size: 10)),
                const SizedBox(height: 8),
                Text(
                  service.description,
                  style: AppTheme.sans(size: 14, color: AppColors.textSecondary, height: 1.6),
                ),
                const SizedBox(height: 20),
                Text('TEHNIČARI', style: AppTheme.eyebrow(color: AppColors.textMuted, size: 10)),
                const SizedBox(height: 8),
                Text(
                  technicians.isEmpty
                      ? 'Trenutno nema dostupnih tehničara.'
                      : technicians.map((t) => t.name).join(', '),
                  style: AppTheme.sans(size: 14, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 28),
                GoldButton(
                  label: 'Zakaži termin',
                  icon: Icons.calendar_month_outlined,
                  onPressed: () => _book(service),
                ),
                const OrnamentDivider(verticalPadding: 32),
                Text('Recenzije (${reviews.length})', style: AppTheme.serif(size: 26)),
                const SizedBox(height: 12),
                if (!auth.isLoggedIn)
                  AppCard(
                    child: Column(
                      children: [
                        Text(
                          'Prijavite se da biste ostavili recenziju.',
                          style: AppTheme.sans(size: 13, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        GoldButton(
                          label: 'Prijava',
                          outlined: true,
                          compact: true,
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
                        ),
                      ],
                    ),
                  )
                else if (!alreadyReviewed)
                  GoldButton(
                    label: 'Ostavi recenziju',
                    outlined: true,
                    icon: Icons.rate_review_outlined,
                    onPressed: () => ReviewFormSheet.show(context, service),
                  ),
                const SizedBox(height: 8),
                if (_loadingReviews)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (reviews.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Još uvek nema recenzija za ovu uslugu.',
                      style: AppTheme.sans(size: 13, color: AppColors.textMuted),
                    ),
                  )
                else
                  for (final review in reviews)
                    ReviewTile(
                      review: review,
                      onDelete: (review.userId == auth.user?.id || auth.isAdmin)
                          ? () => _deleteReview(review)
                          : null,
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.gold),
          const SizedBox(width: 6),
          Text(text, style: AppTheme.sans(size: 13, color: AppColors.goldLight)),
        ],
      ),
    );
  }
}
