import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../navigation/app_routes.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_form_card.dart';
import '../widgets/error_banner.dart';
import '../widgets/gold_button.dart';

/// Ekran prijave. Vraća `true` prethodnom ekranu ako je prijava uspela.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    try {
      final user = await context
          .read<AuthProvider>()
          .login(_emailController.text, _passwordController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Dobrodošli, ${user.name}!')),
      );
      if (user.isAdmin) {
        // administrator odmah ide na admin panel
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Prijava')),
      body: Form(
        key: _formKey,
        child: AuthFormCard(
          title: 'Dobrodošli',
          subtitle: 'Prijavite se na nalog',
          children: [
            if (_error != null) ...[
              ErrorBanner(message: _error!),
              const SizedBox(height: 20),
            ],
            AppTextField(
              label: 'Email adresa',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: 18),
            AppTextField(
              label: 'Lozinka',
              controller: _passwordController,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: Validators.loginPassword,
            ),
            const SizedBox(height: 28),
            GoldButton(label: 'Prijavi se', isLoading: isLoading, onPressed: _submit),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Nemate nalog? ',
                    style: AppTheme.sans(size: 13, color: AppColors.textSecondary)),
                GestureDetector(
                  onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.register),
                  child: Text('Registrujte se',
                      style: AppTheme.sans(size: 13, color: AppColors.gold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
