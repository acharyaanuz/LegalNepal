import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'widgets/consultation_builder.dart';
import 'models.dart';
import 'services/consultation_provider.dart';
import 'services/lawyer_provider.dart';
import 'services/auth_provider.dart';
import 'services/api_service.dart';
import 'messages.dart';

class ConsultationsScreen extends StatefulWidget {
  const ConsultationsScreen({super.key});

  @override
  State<ConsultationsScreen> createState() => _ConsultationsScreenState();
}

class _ConsultationsScreenState extends State<ConsultationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Lawyer? _preSelectedLawyer;
  bool _hasOpenedSheet = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ConsultationProvider.instance.loadConsultations();
      LawyerProvider.instance.loadLawyers();
      _checkRouteArguments();
    });
  }

  void _checkRouteArguments() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['preSelectedLawyer'] is Lawyer) {
      _preSelectedLawyer = args['preSelectedLawyer'] as Lawyer;
      // Wait for lawyers to load, then open sheet
      _waitForLawyersAndOpenSheet();
    }
  }

  Future<void> _waitForLawyersAndOpenSheet() async {
    // Wait a bit for initial load, then check if lawyers are available
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // If lawyers still not loaded, trigger load
    final lawyerProvider = LawyerProvider.instance;
    if (lawyerProvider.allLawyers.isEmpty && !lawyerProvider.isLoading) {
      await lawyerProvider.loadLawyers();
    }

    if (mounted && !_hasOpenedSheet) {
      _hasOpenedSheet = true;
      _showNewConsultationSheet(context, preSelectedLawyer: _preSelectedLawyer);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        title: 'Consultations',
        showBackButton: true,
        backgroundColor: AppColors.primary,
        actions: [
          ConsultationBuilder(
            builder: (context, provider) {
              final unreadManager = UnreadMessageManager();
              int totalUnread = 0;
              for (final consultation in provider.consultations) {
                if (!['cancelled', 'rejected'].contains(consultation.status)) {
                  totalUnread += unreadManager.getUnreadCount(consultation.id);
                }
              }
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Messages',
                    icon: const Icon(Icons.forum_outlined),
                    onPressed: () => Navigator.pushNamed(context, '/messages'),
                  ),
                  if (totalUnread > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        constraints:
                            const BoxConstraints(minWidth: 16, minHeight: 16),
                        child: Text(
                          totalUnread > 99 ? '99+' : totalUnread.toString(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textWhite,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            color: AppColors.backgroundWhite,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textLight,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Pending'),
                Tab(text: 'Active'),
                Tab(text: 'Past'),
              ],
            ),
          ),
          // Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                _ConsultationList(statusFilter: null),
                _ConsultationList(statusFilter: 'pending'),
                _ConsultationList(statusFilter: 'accepted'),
                _ConsultationList(statusFilter: 'completed,cancelled'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showNewConsultationSheet(BuildContext context,
      {Lawyer? preSelectedLawyer}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _NewConsultationSheet(preSelectedLawyer: preSelectedLawyer),
    );
  }
}

class _ConsultationList extends StatelessWidget {
  final String? statusFilter;

  const _ConsultationList({this.statusFilter});

  @override
  Widget build(BuildContext context) {
    return ConsultationBuilder(
      builder: (context, provider) {
        if (provider.isLoading && provider.consultations.isEmpty) {
          return const AppLoadingIndicator(message: 'Loading consultations...');
        }

        List<Consultation> filtered = provider.consultations;
        if (statusFilter != null) {
          final statuses = statusFilter!.split(',');
          filtered = provider.consultations
              .where((c) => statuses.contains(c.status))
              .toList();
        }

        if (filtered.isEmpty) {
          return AppEmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'No Consultations',
            message: statusFilter == 'pending'
                ? 'You have no pending consultation requests'
                : statusFilter == 'accepted'
                    ? 'No active consultations at the moment'
                    : 'Your consultation history will appear here',
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadConsultations(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final consultation = filtered[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ConsultationCard(
                  consultation: consultation,
                  onTap: () => _showConsultationDetail(context, consultation),
                  onAction: consultation.status == 'pending'
                      ? () => _showCancelDialog(context, consultation, provider)
                      : null,
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showConsultationDetail(
      BuildContext context, Consultation consultation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _ConsultationDetailSheet(consultation: consultation),
    );
  }

  void _showCancelDialog(BuildContext context, Consultation consultation,
      ConsultationProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Consultation'),
        content: const Text(
            'Are you sure you want to cancel this consultation request?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('No')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.cancelConsultation(consultation.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(provider.error ?? 'Consultation cancelled'),
                    backgroundColor: provider.error == null
                        ? AppColors.success
                        : AppColors.error,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }
}

class _NewConsultationSheet extends StatefulWidget {
  final Lawyer? preSelectedLawyer;

  const _NewConsultationSheet({this.preSelectedLawyer});

  @override
  State<_NewConsultationSheet> createState() => _NewConsultationSheetState();
}

class _NewConsultationSheetState extends State<_NewConsultationSheet> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _dateController = TextEditingController();

  Lawyer? _selectedLawyer;
  String? _selectedCategory;
  String _preferredMethod = 'online';
  DateTime _preferredDate = DateTime.now().add(const Duration(days: 3));
  bool _lawyerPreSelected = false;
  bool _activeConsultationWarningShown = false;

  @override
  void initState() {
    super.initState();
    _dateController.text = _formatDate(_preferredDate);

    // Set pre-selected lawyer if provided
    if (widget.preSelectedLawyer != null) {
      _selectedLawyer = widget.preSelectedLawyer!;
      _selectedCategory = _categoryForLawyer(_selectedLawyer!);
      _lawyerPreSelected = true;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check if pre-selected lawyer has active consultation after providers are available
    if (_lawyerPreSelected && _selectedLawyer != null) {
      final consultationProvider = ConsultationProvider.instance;
      // Check using userId since that's what the backend uses
      if (_selectedLawyer!.userId.isNotEmpty &&
          !_activeConsultationWarningShown &&
          consultationProvider
              .hasActiveConsultationWithLawyer(_selectedLawyer!.userId)) {
        _activeConsultationWarningShown = true;
        // Show warning and allow user to select another lawyer
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            final messenger = ScaffoldMessenger.of(context);
            messenger.showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 15),
                content: Text(
                    'You already have an active consultation with ${_selectedLawyer!.name}. Please choose another lawyer.'),
                backgroundColor: AppColors.warning,
                action: SnackBarAction(
                  label: 'OK',
                  textColor: AppColors.textWhite,
                  onPressed: () {
                    messenger.hideCurrentSnackBar();
                    if (!mounted) return;
                    setState(() {
                      _selectedLawyer = null;
                      _selectedCategory = null;
                      _lawyerPreSelected = false;
                    });
                  },
                ),
              ),
            );
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String? _categoryForLawyer(Lawyer lawyer) {
    final areas = [lawyer.specialization, ...?lawyer.practiceAreas];
    for (final area in areas) {
      final normalized = area.toLowerCase();
      if (normalized.contains('family')) return 'family';
      if (normalized.contains('criminal')) return 'criminal';
      if (normalized.contains('property') || normalized.contains('land')) {
        return 'property';
      }
      if (normalized.contains('business') || normalized.contains('corporate')) {
        return 'business';
      }
      if (normalized.contains('employment') ||
          normalized.contains('labour') ||
          normalized.contains('labor')) {
        return 'employment';
      }
      if (normalized.contains('immigration')) return 'immigration';
      if (normalized.contains('consumer')) return 'consumer';
      if (normalized.contains('civil')) return 'civil';
    }
    return null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _preferredDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _preferredDate) {
      setState(() {
        _preferredDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLawyer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a lawyer'),
            backgroundColor: AppColors.error),
      );
      return;
    }

    // Validate that the lawyer has a userId (User account with lawyer profile)
    if (_selectedLawyer!.userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Selected lawyer profile is incomplete. Please choose another lawyer.'),
            backgroundColor: AppColors.error),
      );
      return;
    }

    final provider = ConsultationProvider.instance;
    final success = await provider.createConsultation(
      lawyerId: _selectedLawyer!
          .id, // LawyerProfile ID - for checking existing consultations
      lawyerUserId: _selectedLawyer!
          .userId, // User ID - for API call (backend expects User with role="lawyer")
      category: _selectedCategory ?? 'general',
      preferredDate: _preferredDate,
      method: _preferredMethod,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      final messenger = ScaffoldMessenger.of(context);
      // createConsultation emits several provider notifications. Let the
      // sheet's Consumers process the queued rebuild before removing the route.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(
            content: Text('Consultation request submitted!'),
            backgroundColor: AppColors.success),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(provider.error ?? 'Failed to submit'),
            backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lawyerProvider = LawyerProvider.instance;
    final consultationProvider = ConsultationProvider.instance;
    return ListenableBuilder(
      listenable: consultationProvider,
      builder: (context, _) {
        final unavailableLawyerUserIds =
            consultationProvider.lawyersWithActiveConsultationUserIds;

        // Build available lawyers list, ensuring pre-selected lawyer is included
        final availableLawyers =
            consultationProvider.getAvailableLawyers(lawyerProvider.allLawyers);

        // Check if pre-selected lawyer is available (compare by userId)
        final isPreSelectedLawyerAvailable = _selectedLawyer != null
            ? _selectedLawyer!.userId.isNotEmpty &&
                !unavailableLawyerUserIds.contains(_selectedLawyer!.userId)
            : true;

        // If pre-selected lawyer became unavailable, clear selection
        if (_lawyerPreSelected && !isPreSelectedLawyerAvailable) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _selectedLawyer = null;
                _selectedCategory = null;
                _lawyerPreSelected = false;
              });
            }
          });
        }

        // Dropdown values use profile IDs rather than Lawyer object identity.
        // This also collapses duplicate API rows and keeps a preselected lawyer
        // selectable while the lawyer list is still loading.
        final dropdownLawyersById = <String, Lawyer>{};
        for (final lawyer in availableLawyers) {
          if (lawyer.id.isNotEmpty) {
            dropdownLawyersById.putIfAbsent(lawyer.id, () => lawyer);
          }
        }
        if (_selectedLawyer != null && _selectedLawyer!.id.isNotEmpty) {
          dropdownLawyersById.putIfAbsent(
              _selectedLawyer!.id, () => _selectedLawyer!);
        }
        final dropdownLawyers = dropdownLawyersById.values.toList();
        final selectedLawyerId =
            dropdownLawyersById.containsKey(_selectedLawyer?.id)
                ? _selectedLawyer!.id
                : null;

        return Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: const BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('New Consultation',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Form
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Lawyer selection
                        Text('Select Lawyer',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),

                        // Show info if pre-selected lawyer is locked
                        if (_lawyerPreSelected && _selectedLawyer != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.lock_outline,
                                    size: 18, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Lawyer pre-selected from profile: ${_selectedLawyer!.name}',
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Lawyer dropdown
                        DropdownButtonFormField<String>(
                          key: ValueKey('lawyer-${selectedLawyerId ?? ''}'),
                          initialValue: selectedLawyerId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Choose a lawyer',
                            prefixIcon: const Icon(Icons.person_outline),
                            helperText: _lawyerPreSelected
                                ? 'Lawyer pre-selected from profile'
                                : (dropdownLawyers.isEmpty
                                    ? 'No available lawyers (all have active consultations)'
                                    : null),
                          ),
                          items: dropdownLawyers.map((lawyer) {
                            final lawyerUserId = lawyer.userId;
                            final isUnavailable = lawyerUserId.isNotEmpty &&
                                unavailableLawyerUserIds
                                    .contains(lawyerUserId) &&
                                lawyer.id != _selectedLawyer?.id;
                            return DropdownMenuItem<String>(
                              value: lawyer.id,
                              enabled: !isUnavailable,
                              child: Text(
                                '${lawyer.name} - ${lawyer.specialization} (Rs. ${lawyer.fee?.toStringAsFixed(0) ?? 0})'
                                '${isUnavailable ? ' (Active consultation)' : ''}',
                                style: TextStyle(
                                  color: isUnavailable
                                      ? AppColors.textLight
                                      : AppColors.textDark,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: _lawyerPreSelected
                              ? null
                              : (lawyerId) {
                                  if (lawyerId != null) {
                                    final value = dropdownLawyersById[lawyerId];
                                    final valueUserId = value?.userId ?? '';
                                    if (value != null &&
                                        (valueUserId.isEmpty ||
                                            !unavailableLawyerUserIds
                                                .contains(valueUserId))) {
                                      setState(() {
                                        _selectedLawyer = value;
                                        _selectedCategory =
                                            _categoryForLawyer(value);
                                      });
                                    }
                                  }
                                },
                          validator: (lawyerId) {
                            if (_lawyerPreSelected) return null;
                            if (lawyerId == null) {
                              return 'Please select a lawyer';
                            }
                            final value = dropdownLawyersById[lawyerId];
                            if (value == null) {
                              return 'Please select a lawyer';
                            }
                            if (value.userId.isEmpty) {
                              return 'Selected lawyer profile is incomplete';
                            }
                            if (unavailableLawyerUserIds
                                .contains(value.userId)) {
                              return 'You already have an active consultation with this lawyer';
                            }
                            return null;
                          },
                        ),

                        // Show unavailable lawyers info
                        if (unavailableLawyerUserIds.isNotEmpty &&
                            !_lawyerPreSelected) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color:
                                      AppColors.warning.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline,
                                    size: 18, color: AppColors.warning),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${unavailableLawyerUserIds.length} lawyer(s) hidden - you already have active consultations with them',
                                    style: const TextStyle(
                                        color: AppColors.warning, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        // Category
                        Text('Legal Category',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          key: ValueKey('category-${_selectedCategory ?? ''}'),
                          initialValue: _selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Select category',
                            prefixIcon: Icon(Icons.folder_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'family', child: Text('Family Law')),
                            DropdownMenuItem(
                                value: 'criminal', child: Text('Criminal Law')),
                            DropdownMenuItem(
                                value: 'property',
                                child: Text('Property & Land Law')),
                            DropdownMenuItem(
                                value: 'business',
                                child: Text('Business & Corporate')),
                            DropdownMenuItem(
                                value: 'employment',
                                child: Text('Employment Law')),
                            DropdownMenuItem(
                                value: 'civil', child: Text('Civil Law')),
                            DropdownMenuItem(
                                value: 'immigration',
                                child: Text('Immigration Law')),
                            DropdownMenuItem(
                                value: 'consumer',
                                child: Text('Consumer Rights')),
                          ],
                          onChanged: (value) =>
                              setState(() => _selectedCategory = value),
                          validator: (_) => _selectedCategory == null
                              ? 'Please select a category'
                              : null,
                        ),
                        const SizedBox(height: 20),
                        // Method
                        Text('Consultation Method',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _MethodOption(
                                icon: Icons.video_call,
                                label: 'Online',
                                value: 'online',
                                groupValue: _preferredMethod,
                                onChanged: (value) =>
                                    setState(() => _preferredMethod = value!),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MethodOption(
                                icon: Icons.location_on,
                                label: 'In-Person',
                                value: 'in-person',
                                groupValue: _preferredMethod,
                                onChanged: (value) =>
                                    setState(() => _preferredMethod = value!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _preferredMethod == 'online'
                              ? 'Online meeting links and video calls are not provided by the app. Arrange meeting details with the lawyer after acceptance.'
                              : 'Confirm the meeting address directly with the lawyer after acceptance.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Payments are arranged directly with the lawyer; the app does not collect fees.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 20),
                        // Date
                        Text('Preferred Date',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: _pickDate,
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Select date',
                              prefixIcon: Icon(Icons.calendar_today),
                              suffixIcon: Icon(Icons.arrow_drop_down),
                            ),
                            child: Text(_dateController.text,
                                style: Theme.of(context).textTheme.bodyLarge),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Notes
                        Text('Additional Notes (Optional)',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        AppTextField(
                          controller: _notesController,
                          label: 'Notes',
                          hint: 'Any specific details about your case...',
                          prefixIcon: Icons.note_outlined,
                          maxLines: 3,
                          validator: (value) =>
                              value != null && value.length > 500
                                  ? 'Maximum 500 characters'
                                  : null,
                        ),
                        const SizedBox(height: 30),
                        // Submit
                        ConsultationBuilder(
                          builder: (context, provider) {
                            return AppPrimaryButton(
                              label: 'Submit Request',
                              onPressed: _submit,
                              isLoading: provider.isSubmitting,
                              fullWidth: true,
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MethodOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;

  const _MethodOption({
    required this.icon,
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = groupValue == value;
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.borderLight,
              width: isSelected ? 2 : 1),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 28,
                color: isSelected ? AppColors.primary : AppColors.textMedium),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color:
                        isSelected ? AppColors.primary : AppColors.textDark)),
          ],
        ),
      ),
    );
  }
}

class _ConsultationDetailSheet extends StatelessWidget {
  final Consultation consultation;

  const _ConsultationDetailSheet({required this.consultation});

  @override
  Widget build(BuildContext context) {
    final statusColor = consultation.getStatusColor();
    final statusLabel = consultation.getStatusLabel();

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.1),
                        backgroundImage:
                            consultation.lawyer?.avatarUrl.isNotEmpty == true
                                ? NetworkImage(consultation.lawyer!.avatarUrl)
                                : null,
                        child: consultation.lawyer?.avatarUrl.isEmpty ?? true
                            ? Text(
                                consultation.lawyer?.name
                                        .split(' ')
                                        .map((n) => n[0])
                                        .take(2)
                                        .join() ??
                                    'L',
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary),
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(consultation.lawyer?.name ?? 'Lawyer',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            Text(consultation.lawyer?.specialization ?? '',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: AppColors.secondary)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: AppDecorations.statusBadge(statusColor),
                        child: Text(statusLabel,
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: statusColor)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Details
                  _DetailRow(
                      icon: Icons.calendar_today,
                      label: 'Date',
                      value: _formatDate(consultation.preferredDate)),
                  _DetailRow(
                      icon: Icons.access_time,
                      label: 'Time',
                      value: _formatTime(consultation.preferredDate)),
                  _DetailRow(
                      icon: consultation.method == 'online'
                          ? Icons.video_call
                          : Icons.location_on,
                      label: 'Method',
                      value: consultation.method == 'online'
                          ? 'Online'
                          : 'In-Person'),
                  _DetailRow(
                      icon: Icons.category,
                      label: 'Category',
                      value: _formatCategory(consultation.category)),
                  if (consultation.address != null)
                    _DetailRow(
                        icon: Icons.location_on,
                        label: 'Location',
                        value: consultation.address!),
                  if (consultation.meetingLink != null)
                    _DetailRow(
                        icon: Icons.link,
                        label: 'Meeting Link',
                        value: consultation.meetingLink!),
                  const SizedBox(height: 24),
                  if (consultation.notes != null &&
                      consultation.notes!.isNotEmpty) ...[
                    Text('Notes',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(consultation.notes!,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                    const SizedBox(height: 24),
                  ],
                  // Timeline
                  Text('Timeline',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  _TimelineItem(
                    title: 'Requested',
                    time: consultation.createdAt ?? consultation.preferredDate,
                    isActive: true,
                    isFirst: true,
                  ),
                  if (['accepted', 'completed'].contains(consultation.status))
                    _TimelineItem(
                      title: 'Confirmed',
                      time: consultation.updatedAt ??
                          consultation.preferredDate
                              .add(const Duration(hours: 2)),
                      isActive: true,
                    ),
                  if (consultation.status == 'completed')
                    _TimelineItem(
                      title: 'Completed',
                      time: consultation.updatedAt ??
                          consultation.preferredDate
                              .add(const Duration(days: 1)),
                      isActive: true,
                      isLast: true,
                    ),
                  if (consultation.status == 'cancelled')
                    _TimelineItem(
                      title: 'Cancelled',
                      time: consultation.updatedAt ?? DateTime.now(),
                      isActive: true,
                      isLast: true,
                      color: AppColors.error,
                    ),
                ],
              ),
            ),
          ),
          // Actions
          if (consultation.status == 'pending')
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'Cancel',
                      icon: Icons.cancel_outlined,
                      onPressed: () async {
                        final provider = ConsultationProvider.instance;
                        final messenger = ScaffoldMessenger.of(context);
                        final shouldCancel = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Cancel request?'),
                            content: const Text(
                                'This will cancel your pending consultation request.'),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: const Text('Keep request')),
                              FilledButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: const Text('Cancel request')),
                            ],
                          ),
                        );
                        if (shouldCancel != true) return;
                        if (!context.mounted) return;
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        final success =
                            await provider.cancelConsultation(consultation.id);
                        messenger.showSnackBar(SnackBar(
                          content: Text(success
                              ? 'Consultation cancelled'
                              : provider.error ??
                                  'Unable to cancel consultation'),
                          backgroundColor:
                              success ? AppColors.success : AppColors.error,
                        ));
                      },
                    ),
                  ),
                ],
              ),
            ),
          if (consultation.status == 'completed' &&
              !consultation.hasReview &&
              !AuthProvider.instance.isLawyer)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: AppPrimaryButton(
                label: 'Rate Lawyer',
                icon: Icons.star_outline,
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => _ReviewDialog(consultation: consultation),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference == -1) return 'Yesterday';
    if (difference > 0 && difference < 7) return 'In $difference days';
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatCategory(String category) {
    const categories = {
      'family': 'Family Law',
      'criminal': 'Criminal Law',
      'property': 'Property & Land Law',
      'business': 'Business & Corporate',
      'employment': 'Employment Law',
      'civil': 'Civil Law',
      'immigration': 'Immigration Law',
      'consumer': 'Consumer Rights',
    };
    return categories[category] ?? category.capitalize();
  }
}

class _ReviewDialog extends StatefulWidget {
  final Consultation consultation;

  const _ReviewDialog({required this.consultation});

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _commentController = TextEditingController();
  int _rating = 0;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      setState(() => _error = 'Select a star rating.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ApiService().postJson(
        'consultations/${widget.consultation.id}/review/',
        {'rating': _rating, 'comment': _commentController.text.trim()},
      );
      if (!mounted) return;
      LawyerProvider.instance.loadLawyers();
      Navigator.pop(context);
      messenger.showSnackBar(
          const SnackBar(content: Text('Thanks for rating your lawyer.')));
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rate your lawyer'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            5,
            (index) => IconButton(
              tooltip: '${index + 1} stars',
              onPressed: _saving
                  ? null
                  : () => setState(() {
                        _rating = index + 1;
                        _error = null;
                      }),
              icon: Icon(index < _rating ? Icons.star : Icons.star_outline,
                  color: AppColors.accent),
            ),
          ),
        ),
        TextField(
          controller: _commentController,
          maxLines: 3,
          maxLength: 1000,
          decoration: const InputDecoration(labelText: 'Comment (optional)'),
        ),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: AppColors.error)),
      ]),
      actions: [
        TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? 'Sending…' : 'Submit')),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textMedium),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppColors.textLight)),
                Text(value, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String title;
  final DateTime time;
  final bool isActive;
  final bool isFirst;
  final bool isLast;
  final Color? color;

  const _TimelineItem({
    required this.title,
    required this.time,
    required this.isActive,
    this.isFirst = false,
    this.isLast = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = color ?? AppColors.primary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            if (!isFirst)
              Container(
                  width: 2,
                  height: 20,
                  color: isActive ? itemColor : AppColors.borderLight),
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: isActive ? itemColor : AppColors.borderLight,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.backgroundWhite, width: 3),
              ),
              child: isActive
                  ? const Icon(Icons.check,
                      size: 10, color: AppColors.textWhite)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: isActive ? itemColor : AppColors.borderLight,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isActive ? itemColor : AppColors.textMedium)),
                Text(
                    '${time.day}/${time.month}/${time.year} at ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textMedium)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
