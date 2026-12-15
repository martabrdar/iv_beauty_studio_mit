import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/review.dart';
import '../models/salon_service.dart';
import '../providers/auth_provider.dart';
import '../providers/services_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_text_field.dart';
import 'error_banner.dart';
import 'gold_button.dart';
import 'rating_stars.dart';

/// Donji panel sa formom za novu recenziju (ocena + komentar).
class ReviewFormSheet extends StatefulWidget {
  const ReviewFormSheet({super.key, required this.service});

  final SalonService service;

  static Future<void> show(BuildContext context, SalonService service) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (_) => ReviewFormSheet(service: service),
    );
  }

  @override
  State<ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<ReviewFormSheet> {
  final _commentController = TextEditingController();
  int _rating = 5;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = context.read<AuthProvider>().user!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await context.read<ServicesProvider>().addReview(
            Review(
              id: '',
              serviceId: widget.service.id,
              userId: user.id,
              userName: user.name,
              rating: _rating,
              comment: _commentController.text.trim(),
              createdAt: DateTime.now(),
            ),
          );
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Hvala na recenziji!')),
      );
    } catch (e) {
      setState(() {
        _isSaving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('VAŠA RECENZIJA', style: AppTheme.eyebrow(size: 10)),
          const SizedBox(height: 4),
          Text(widget.service.name, style: AppTheme.serif(size: 26)),
          const SizedBox(height: 18),
          if (_error != null) ...[
            ErrorBanner(message: _error!),
            const SizedBox(height: 16),
          ],
          RatingStars(
            rating: _rating.toDouble(),
            size: 34,
            onChanged: (value) => setState(() => _rating = value),
          ),
          const SizedBox(height: 18),
          AppTextField(
            label: 'Komentar',
            controller: _commentController,
            hint: 'Kako vam se dopala usluga?',
            maxLines: 4,
          ),
          const SizedBox(height: 22),
          GoldButton(label: 'Pošalji recenziju', isLoading: _isSaving, onPressed: _submit),
        ],
      ),
    );
  }
}
