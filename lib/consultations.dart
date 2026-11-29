import 'package:flutter/material.dart';

import 'theme.dart';
import 'models.dart';
import 'api_service.dart';

class ConsultationsScreen extends StatefulWidget {
  const ConsultationsScreen({super.key});

  @override
  State<ConsultationsScreen> createState() => _ConsultationsScreenState();
}

class _ConsultationsScreenState extends State<ConsultationsScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCategory;
  String? _preferredMethod;
  DateTime? _preferredDate;
  final _dateController = TextEditingController();
  final _notesController = TextEditingController();

  List<Lawyer> _availableLawyers = [];
  Lawyer? _selectedLawyer;
  bool _loadingLawyers = true;
  bool _submitting = false;
  List<Map<String, dynamic>> _requests = [];
  bool _routeLoaded = false;

  @override
  void initState() {
    super.initState();
    _preferredDate = DateTime.now().add(const Duration(days: 7));
    _dateController.text = _formatDate(_preferredDate!);
    _loadLawyers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_routeLoaded) {
      _routeLoaded = true;
      final selected = ModalRoute.of(context)?.settings.arguments;
      if (selected is Lawyer) _selectedLawyer = selected;
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadLawyers() async {
    try {
      final results = await Future.wait([
        ApiService.instance.lawyers(),
        ApiService.instance.consultations(),
      ]);
      _availableLawyers = results[0] as List<Lawyer>;
      _requests = results[1] as List<Map<String, dynamic>>;
      if (_selectedLawyer != null) {
        for (final lawyer in _availableLawyers) {
          if (lawyer.id == _selectedLawyer!.id) _selectedLawyer = lawyer;
        }
      }
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _loadingLawyers = false);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month}/${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultation Request'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your requests',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              if (_requests.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No consultation requests yet.'),
                ),
              ..._requests.map(
                (request) => Card(
                  child: ListTile(
                    title: Text(
                      request['subject']?.toString() ?? 'Consultation',
                    ),
                    subtitle: Text(
                      '${request['lawyer_name'] ?? 'Lawyer'} · ${request['status'] ?? 'requested'}',
                    ),
                    trailing: request['status'] == 'requested'
                        ? IconButton(
                            tooltip: 'Cancel request',
                            icon: const Icon(Icons.cancel_outlined),
                            onPressed: () =>
                                _cancelRequest(request['id'].toString()),
                          )
                        : Text(request['status']?.toString() ?? ''),
                  ),
                ),
              ),
              const Divider(height: 32),
              const Text(
                'Request a consultation',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              // Lawyer selection
              DropdownButtonFormField<Lawyer>(
                decoration: InputDecoration(
                  labelText: 'Select Lawyer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
                initialValue: _selectedLawyer,
                hint: Text(
                  _loadingLawyers
                      ? 'Loading lawyers…'
                      : 'Select an available lawyer',
                ),
                isExpanded: true,
                items: _availableLawyers.map((Lawyer lawyer) {
                  return DropdownMenuItem(
                    value: lawyer,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Row(
                        children: [
                          const Icon(Icons.person, size: 20),
                          const SizedBox(width: 8),
                          Text(lawyer.name),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (Lawyer? newValue) {
                  setState(() => _selectedLawyer = newValue);
                },
                validator: (value) =>
                    value == null ? 'Please select a lawyer' : null,
              ),
              const SizedBox(height: 24),

              // Category selection
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Legal Category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.folder),
                ),
                initialValue: _selectedCategory,
                items: const [
                  DropdownMenuItem(value: 'family', child: Text('Family Law')),
                  DropdownMenuItem(
                    value: 'criminal',
                    child: Text('Criminal Law'),
                  ),
                  DropdownMenuItem(
                    value: 'property',
                    child: Text('Property & Land'),
                  ),
                  DropdownMenuItem(
                    value: 'business',
                    child: Text('Business & Corporate'),
                  ),
                  DropdownMenuItem(value: 'civil', child: Text('Civil Law')),
                ],
                onChanged: (String? newValue) {
                  setState(() => _selectedCategory = newValue);
                },
                validator: (value) =>
                    value == null ? 'Please select a category' : null,
              ),
              const SizedBox(height: 24),

              // Preferred method
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Consultation Method',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.video_call),
                ),
                initialValue: _preferredMethod,
                items: const [
                  DropdownMenuItem(
                    value: 'in-person',
                    child: Text('In-person'),
                  ),
                  DropdownMenuItem(value: 'online', child: Text('Online')),
                ],
                onChanged: (String? newValue) {
                  setState(() => _preferredMethod = newValue);
                },
                validator: (value) =>
                    value == null ? 'Please select a method' : null,
              ),
              const SizedBox(height: 24),

              // Preferred date
              ListTile(
                title: const Text('Preferred Date'),
                trailing: Text(
                  _dateController.text,
                  style: const TextStyle(color: AppColors.secondary),
                ),
                onTap: _pickDate,
              ),
              const SizedBox(height: 24),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'Additional Notes (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'Any specific details about your case...',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                maxLines: 3,
                validator: (value) => value != null && value.length > 500
                    ? 'Maximum 500 characters'
                    : null,
              ),
              const SizedBox(height: 32),

              // Submit button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed:
                    _submitting || _loadingLawyers ? null : _submitConsultation,
                child: Text(
                  _submitting ? 'Sending…' : 'Submit Consultation Request',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _preferredDate!,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _preferredDate) {
      setState(() {
        _preferredDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _submitConsultation() async {
    if (!(_formKey.currentState?.validate() ?? false) ||
        _selectedLawyer == null ||
        _preferredDate == null) return;
    setState(() => _submitting = true);
    final label = switch (_selectedCategory) {
      'family' => 'Family Law',
      'criminal' => 'Criminal Law',
      'property' => 'Property Law',
      'business' => 'Business Law',
      'civil' => 'Civil Law',
      _ => 'Legal consultation',
    };
    final notes = _notesController.text.trim();
    try {
      await ApiService.instance.createConsultation(
        lawyerUserId: _selectedLawyer!.userId,
        subject: label,
        description:
            'Consultation method: $_preferredMethod. ${notes.isEmpty ? 'No additional notes.' : notes}',
        scheduledAt: _preferredDate!,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Request sent. You can track its status in Consultations.',
            ),
          ),
        );
        _notesController.clear();
        await _loadLawyers();
      }
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _cancelRequest(String id) async {
    try {
      await ApiService.instance.updateConsultation(id, {'status': 'cancelled'});
      await _loadLawyers();
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}
