import 'package:flutter/material.dart';

import 'services/api_service.dart';
import 'services/auth_provider.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';

class LawyerProfileScreen extends StatefulWidget {
  const LawyerProfileScreen({super.key});

  @override
  State<LawyerProfileScreen> createState() => _LawyerProfileScreenState();
}

class _LawyerProfileScreenState extends State<LawyerProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();
  final _bar = TextEditingController();
  final _bio = TextEditingController();
  final _specializations = TextEditingController();
  final _experience = TextEditingController(text: '0');
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _fee = TextEditingController(text: '0');
  bool _loading = true;
  bool _saving = false;
  bool _creating = false;
  String _verified = 'Not verified';
  String _rating = '0.00';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!AuthProvider.instance.isLawyer) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      } else {
        _load();
      }
    });
  }

  Future<void> _load() async {
    try {
      final data = await _api.getJson('lawyers/me/');
      _bar.text = data['bar_number']?.toString() ?? '';
      _bio.text = data['bio']?.toString() ?? '';
      final specs = data['specializations'];
      _specializations.text =
          specs is List ? specs.join(', ') : (specs?.toString() ?? '');
      _experience.text = data['years_experience']?.toString() ?? '0';
      _address.text = data['office_address']?.toString() ?? '';
      _city.text = data['city']?.toString() ?? '';
      _fee.text = data['consultation_fee']?.toString() ?? '0';
      _verified = data['is_verified'] == true ? 'Verified' : 'Not verified';
      _rating = data['rating']?.toString() ?? '0.00';
    } catch (_) {
      _creating = true;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final body = <String, dynamic>{
        'bar_number': _bar.text.trim(),
        'bio': _bio.text.trim(),
        'specializations': _specializations.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'years_experience': int.parse(_experience.text),
        'office_address': _address.text.trim(),
        'city': _city.text.trim(),
        'consultation_fee': _fee.text.trim(),
      };
      if (_creating) {
        await _api.postJson('lawyers/me/', body);
        _creating = false;
      } else {
        await _api.patchJson('lawyers/me/', body);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Lawyer profile saved'),
            backgroundColor: AppColors.success));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString()), backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _bar.dispose();
    _bio.dispose();
    _specializations.dispose();
    _experience.dispose();
    _address.dispose();
    _city.dispose();
    _fee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthProvider.instance.isLawyer) {
      return const Scaffold(
          body: Center(
              child: Text('This profile is available to lawyer accounts.')));
    }
    return Scaffold(
      appBar: const AppTopBar(title: 'Lawyer Profile', showBackButton: true),
      body: _loading
          ? const AppLoadingIndicator(message: 'Loading profile...')
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('Verification: $_verified  |  Rating: $_rating',
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  AppTextField(
                      controller: _bar,
                      label: 'Bar number',
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Bar number is required'
                          : null),
                  const SizedBox(height: 12),
                  AppTextField(controller: _bio, label: 'Bio', maxLines: 4),
                  const SizedBox(height: 12),
                  AppTextField(
                      controller: _specializations,
                      label: 'Specializations',
                      hint: 'Comma separated'),
                  const SizedBox(height: 12),
                  AppTextField(
                      controller: _experience,
                      label: 'Years of experience',
                      keyboardType: TextInputType.number,
                      validator: (v) => int.tryParse(v ?? '') == null
                          ? 'Enter a valid number'
                          : null),
                  const SizedBox(height: 12),
                  AppTextField(controller: _address, label: 'Office address'),
                  const SizedBox(height: 12),
                  AppTextField(controller: _city, label: 'City'),
                  const SizedBox(height: 12),
                  AppTextField(
                      controller: _fee,
                      label: 'Consultation fee',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => double.tryParse(v ?? '') == null
                          ? 'Enter a valid fee'
                          : null),
                  const SizedBox(height: 20),
                  AppPrimaryButton(
                      label: 'Save profile',
                      icon: Icons.save,
                      isLoading: _saving,
                      onPressed: _saving ? null : _save),
                ],
              ),
            ),
    );
  }
}
