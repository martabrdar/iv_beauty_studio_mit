import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/salon_service.dart';
import '../../providers/services_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/admin/admin_guard.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/gold_button.dart';

/// Forma za dodavanje nove ili izmenu postojeće usluge.
/// Ako je [service] `null`, kreira se nova usluga.
class ServiceFormScreen extends StatefulWidget {
  const ServiceFormScreen({super.key, this.service});

  final SalonService? service;

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.service?.name);
  late final _descriptionController = TextEditingController(text: widget.service?.description);
  late final _priceController = TextEditingController(text: widget.service?.price.toString());
  late final _durationController =
      TextEditingController(text: widget.service?.durationMin.toString());
  late final _imageController = TextEditingController(text: widget.service?.imageUrl);
  late String _category = widget.service?.category ?? ServiceCategory.manikir;
  late bool _featured = widget.service?.featured ?? false;

  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.service != null;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final base = widget.service ??
        const SalonService(id: '', name: '', description: '', price: 0, durationMin: 0, category: '');
    final service = base.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: int.parse(_priceController.text.trim()),
      durationMin: int.parse(_durationController.text.trim()),
      category: _category,
      imageUrl: _imageController.text.trim(),
      featured: _featured,
    );

    try {
      final provider = context.read<ServicesProvider>();
      if (_isEdit) {
        await provider.updateService(service);
      } else {
        await provider.createService(service);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEdit ? 'Usluga je izmenjena.' : 'Usluga je dodata.')),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: Text(_isEdit ? 'Izmena usluge' : 'Nova usluga')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_error != null) ...[
                ErrorBanner(message: _error!),
                const SizedBox(height: 16),
              ],
              AppTextField(
                label: 'Naziv usluge',
                controller: _nameController,
                validator: (v) => Validators.required(v, 'Naziv'),
              ),
              const SizedBox(height: 18),
              Text('KATEGORIJA', style: AppTheme.eyebrow(color: AppColors.textMuted, size: 10.5)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: DropdownButton<String>(
                  value: _category,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  dropdownColor: AppColors.surfaceLight,
                  iconEnabledColor: AppColors.gold,
                  items: [
                    for (final c in ServiceCategory.all)
                      DropdownMenuItem(value: c, child: Text(c, style: AppTheme.sans())),
                  ],
                  onChanged: (value) => setState(() => _category = value!),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Cena (RSD)',
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      validator: (v) => Validators.positiveNumber(v, 'Cena'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Trajanje (min)',
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      validator: (v) => Validators.positiveNumber(v, 'Trajanje'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'Opis',
                controller: _descriptionController,
                maxLines: 4,
                validator: (v) => Validators.required(v, 'Opis'),
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'URL slike (opciono)',
                controller: _imageController,
                keyboardType: TextInputType.url,
                hint: 'https://...',
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _featured,
                onChanged: (value) => setState(() => _featured = value),
                title: Text('Istaknuta usluga', style: AppTheme.sans()),
                subtitle: Text('Prikazuje se na početnoj strani',
                    style: AppTheme.sans(size: 12, color: AppColors.textMuted)),
              ),
              const SizedBox(height: 20),
              GoldButton(
                label: _isEdit ? 'Sačuvaj izmene' : 'Dodaj uslugu',
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
