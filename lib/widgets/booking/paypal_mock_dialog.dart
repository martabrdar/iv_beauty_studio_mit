import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../gold_button.dart';

/// PRIVREMENA simulacija PayPal plaćanja (sandbox).
/// Vraća `true` ako je "plaćanje" uspešno.
class PaypalMockDialog extends StatefulWidget {
  const PaypalMockDialog({super.key, required this.amountRsd});

  final int amountRsd;

  static Future<bool?> show(BuildContext context, {required int amountRsd}) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PaypalMockDialog(amountRsd: amountRsd),
    );
  }

  @override
  State<PaypalMockDialog> createState() => _PaypalMockDialogState();
}

class _PaypalMockDialogState extends State<PaypalMockDialog> {
  bool _processing = false;

  Future<void> _pay() async {
    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_balance_wallet_outlined, color: AppColors.gold, size: 36),
            const SizedBox(height: 10),
            Text('PayPal plaćanje', style: AppTheme.serif(size: 26)),
            const SizedBox(height: 4),
            Text('TEST OKRUŽENJE', style: AppTheme.eyebrow(color: AppColors.textMuted, size: 9.5)),
            const SizedBox(height: 20),
            Text(
              Formatters.eur(widget.amountRsd),
              style: AppTheme.serif(size: 38, color: AppColors.gold, weight: FontWeight.w600),
            ),
            Text(
              '(${Formatters.price(widget.amountRsd)})',
              style: AppTheme.sans(size: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 24),
            GoldButton(label: 'Plati', isLoading: _processing, onPressed: _pay),
            const SizedBox(height: 10),
            if (!_processing)
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Odustani', style: AppTheme.sans(color: AppColors.textSecondary)),
              ),
          ],
        ),
      ),
    );
  }
}
