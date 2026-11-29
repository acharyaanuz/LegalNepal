import 'package:flutter/material.dart';

import 'api_service.dart';
import 'theme.dart';

class LawyerDashboardScreen extends StatefulWidget {
  const LawyerDashboardScreen({super.key});

  @override
  State<LawyerDashboardScreen> createState() => _LawyerDashboardScreenState();
}

class _LawyerDashboardScreenState extends State<LawyerDashboardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _barNumber = TextEditingController();
  final _specializations = TextEditingController();
  final _experience = TextEditingController(text: '0');
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _bio = TextEditingController();
  final _fee = TextEditingController(text: '0');
  bool _loading = true;
  bool _saving = false;
  bool _hasProfile = false;
  bool _isVerified = false;
  String? _error;
  List<Map<String, dynamic>> _consultations = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _barNumber.dispose();
    _specializations.dispose();
    _experience.dispose();
    _city.dispose();
    _address.dispose();
    _bio.dispose();
    _fee.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final values = await Future.wait([
        ApiService.instance.myLawyerProfile(),
        ApiService.instance.consultations(),
      ]);
      final profile = values[0] as Map<String, dynamic>?;
      _consultations = values[1] as List<Map<String, dynamic>>;
      if (profile != null) {
        _hasProfile = true;
        _isVerified = profile['is_verified'] as bool? ?? false;
        _barNumber.text = profile['bar_number']?.toString() ?? '';
        _specializations.text =
            (profile['specializations'] as List<dynamic>? ?? []).join(', ');
        _experience.text = profile['years_experience']?.toString() ?? '0';
        _city.text = profile['city']?.toString() ?? '';
        _address.text = profile['office_address']?.toString() ?? '';
        _bio.text = profile['bio']?.toString() ?? '';
        _fee.text = profile['consultation_fee']?.toString() ?? '0';
      }
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ApiService.instance.saveLawyerProfile({
        'bar_number': _barNumber.text.trim(),
        'specializations': _specializations.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        'years_experience': int.parse(_experience.text),
        'city': _city.text.trim(),
        'office_address': _address.text.trim(),
        'bio': _bio.text.trim(),
        'consultation_fee': _fee.text.trim(),
      }, create: !_hasProfile);
      _hasProfile = true;
      _message(
        'Profile saved. It will appear as verified only after an administrator reviews it.',
      );
    } on ApiException catch (error) {
      _message(error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _setStatus(String id, String status) async {
    try {
      await ApiService.instance.updateConsultation(id, {'status': status});
      await _load();
    } on ApiException catch (error) {
      _message(error.message);
    }
  }

  void _message(String message) {
    if (mounted)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int lines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          maxLines: lines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          validator: validator,
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (_loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              TextButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lawyer dashboard'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            icon: const Icon(Icons.person),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              _hasProfile
                  ? 'Your lawyer profile'
                  : 'Create your lawyer profile',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (_hasProfile && !_isVerified)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Your profile is waiting for administrator verification and is hidden from client search until approved.',
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _field(
                    'Bar registration number',
                    _barNumber,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  _field('Specializations (comma separated)', _specializations),
                  _field(
                    'Years of experience',
                    _experience,
                    keyboardType: TextInputType.number,
                    validator: (v) => int.tryParse(v ?? '') == null
                        ? 'Enter a whole number'
                        : null,
                  ),
                  _field('City', _city),
                  _field('Office address', _address),
                  _field(
                    'Consultation fee (NPR)',
                    _fee,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) => double.tryParse(v ?? '') == null
                        ? 'Enter a valid amount'
                        : null,
                  ),
                  _field('About your practice', _bio, lines: 3),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _saveProfile,
                      child: Text(_saving ? 'Saving…' : 'Save profile'),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 36),
            Text(
              'Consultation requests',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (_consultations.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No consultation requests yet.'),
              ),
            ..._consultations.map((request) {
              final status = request['status']?.toString() ?? 'requested';
              return Card(
                child: ListTile(
                  title: Text(request['subject']?.toString() ?? 'Consultation'),
                  subtitle: Text(
                    '${request['client_name'] ?? 'Client'} · $status\n${request['description'] ?? ''}',
                  ),
                  isThreeLine: true,
                  trailing: status == 'requested'
                      ? PopupMenuButton<String>(
                          onSelected: (value) =>
                              _setStatus(request['id'].toString(), value),
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'accepted',
                              child: Text('Accept'),
                            ),
                            PopupMenuItem(
                              value: 'rejected',
                              child: Text('Decline'),
                            ),
                          ],
                        )
                      : null,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
