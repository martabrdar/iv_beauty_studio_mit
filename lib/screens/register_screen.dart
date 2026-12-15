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
import '../widgets/password_strength_bar.dart';

/// Ekran registracije: ime, email, lozinka i potvrda lozinke.
/// Lozinke se proveravaju pre slanja zahteva, a server vraća grešku ako je email već registrovan
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    try {
      final user = await context.read<AuthProvider>().register(
            _nameController.text,
            _emailController.text,
            _passwordController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nalog je kreiran. Dobrodošli, ${user.name}!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Registracija')),
      body: Form(
        key: _formKey,
        child: AuthFormCard(
          title: 'Novi nalog',
          subtitle: 'Registrujte se',
          children: [
            if (_error != null) ...[
              ErrorBanner(message: _error!),
              const SizedBox(height: 20),
            ],
            AppTextField(
              label: 'Ime i prezime',
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: Validators.name,
            ),
            const SizedBox(height: 18),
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
              textInputAction: TextInputAction.next,
              validator: Validators.password,
              onChanged: (_) => setState(() {}),
            ),
            PasswordStrengthBar(password: _passwordController.text),
            const SizedBox(height: 6),
            Text(
              'Najmanje 8 karaktera, veliko i malo slovo, broj i specijalni znak.',
              style: AppTheme.sans(size: 11, color: AppColors.textMuted),
            ),
            const SizedBox(height: 18),
            AppTextField(
              label: 'Potvrdite lozinku',
              controller: _confirmController,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (v) => Validators.confirmPassword(v, _passwordController.text),
            ),
            const SizedBox(height: 28),
            GoldButton(label: 'Registruj se', isLoading: isLoading, onPressed: _submit),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Već imate nalog? ',
                    style: AppTheme.sans(size: 13, color: AppColors.textSecondary)),
                GestureDetector(
                  onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                  child: Text('Prijavite se',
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
