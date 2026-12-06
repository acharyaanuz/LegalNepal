import 'package:flutter/material.dart';
import 'widgets/app_notifier_builder.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'models.dart';
import 'services/lawyer_provider.dart';

class LawyerSearchScreen extends StatefulWidget {
  const LawyerSearchScreen({super.key});

  @override
  State<LawyerSearchScreen> createState() => _LawyerSearchScreenState();
}

class _LawyerSearchScreenState extends State<LawyerSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      LawyerProvider.instance.loadLawyers();
      LawyerProvider.instance.loadCategories();
    });
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged([String? value]) {
    LawyerProvider.instance.setSearchQuery(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        title: 'Find a Lawyer',
        showBackButton: true,
        actions: [
          IconButton(
            icon: Icon(
                _showFilters ? Icons.filter_list : Icons.filter_list_outlined),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          ),
        ],
      ),
      body: AppNotifierBuilder<LawyerProvider>(
        notifier: LawyerProvider.instance,
        builder: (context, provider) {
          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: AppSearchBar(
                  controller: _searchController,
                  hintText: 'Search lawyers by name, specialty, or location...',
                  onChanged: _onSearchChanged,
                  onClear: () {
                    _searchController.clear();
                    provider.setSearchQuery('');
                  },
                ),
              ),
              // Category filters
              if (provider.categories.isNotEmpty) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: provider.categories.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _CategoryFilterChip(
                          label: 'All',
                          selected: provider.selectedCategory == null ||
                              provider.selectedCategory == 'All',
                          onTap: () => provider.setCategoryFilter(null),
                        );
                      }
                      final cat = provider.categories[index - 1];
                      return _CategoryFilterChip(
                        label: cat.title,
                        selected: provider.selectedCategory == cat.title,
                        onTap: () => provider.setCategoryFilter(cat.title),
                      );
                    },
                  ),
                ),
              ],
              // Results
              Expanded(
                child: provider.isLoading && provider.filteredLawyers.isEmpty
                    ? const AppLoadingIndicator(message: 'Finding lawyers...')
                    : provider.filteredLawyers.isEmpty
                        ? AppEmptyState(
                            icon: Icons.search_off,
                            title: _searchController.text.isNotEmpty
                                ? 'No Results Found'
                                : 'No Lawyers Available',
                            message: _searchController.text.isNotEmpty
                                ? 'Try adjusting your search or filters'
                                : 'No lawyers match your current filters',
                            action: _searchController.text.isNotEmpty ||
                                    provider.selectedCategory != null
                                ? AppPrimaryButton(
                                    label: 'Clear Filters',
                                    onPressed: () {
                                      _searchController.clear();
                                      provider.setSearchQuery('');
                                      provider.setCategoryFilter(null);
                                    },
                                    fullWidth: false,
                                  )
                                : null,
                          )
                        : RefreshIndicator(
                            onRefresh: () => provider.loadLawyers(),
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: provider.filteredLawyers.length,
                              itemBuilder: (context, index) {
                                final lawyer = provider.filteredLawyers[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: LawyerCard(
                                    lawyer: lawyer,
                                    onTap: () =>
                                        _showLawyerDetail(context, lawyer),
                                    onSave: () =>
                                        provider.toggleSaveLawyer(lawyer),
                                    isSaved: provider.isLawyerSaved(lawyer.id),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLawyerDetail(BuildContext context, Lawyer lawyer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LawyerDetailSheet(
          lawyer: lawyer,
          onBookConsultation: () {
            Navigator.pop(context); // Close the bottom sheet
            _navigateToConsultationWithLawyer(context, lawyer);
          }),
    );
  }

  void _navigateToConsultationWithLawyer(BuildContext context, Lawyer lawyer) {
    Navigator.pushNamed(
      context,
      '/consultations',
      arguments: {'preSelectedLawyer': lawyer},
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppColors.primary.withValues(alpha: 0.2),
        backgroundColor: AppColors.backgroundWhite,
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: selected ? AppColors.primary : AppColors.textDark,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
        side: BorderSide(
            color: selected ? AppColors.primary : AppColors.borderLight),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _LawyerDetailSheet extends StatelessWidget {
  final Lawyer lawyer;
  final VoidCallback? onBookConsultation;

  const _LawyerDetailSheet({required this.lawyer, this.onBookConsultation});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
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
                        radius: 36,
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.1),
                        backgroundImage: lawyer.avatarUrl.isNotEmpty
                            ? NetworkImage(lawyer.avatarUrl)
                            : null,
                        child: lawyer.avatarUrl.isEmpty
                            ? Text(
                                lawyer.name
                                    .split(' ')
                                    .map((n) => n[0])
                                    .take(2)
                                    .join(),
                                style: const TextStyle(
                                    fontSize: 24,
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
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    lawyer.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                if (lawyer.verified)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.verified,
                                            size: 12,
                                            color: AppColors.textWhite),
                                        SizedBox(width: 4),
                                        Text('Verified',
                                            style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textWhite)),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lawyer.specialization,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.work_outline,
                                    size: 14, color: AppColors.textLight),
                                const SizedBox(width: 4),
                                Text(
                                    '${lawyer.experienceYears} years experience',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                            color: AppColors.textMedium)),
                                const SizedBox(width: 16),
                                const Icon(Icons.location_on,
                                    size: 14, color: AppColors.textLight),
                                const SizedBox(width: 4),
                                Text(lawyer.location,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                            color: AppColors.textMedium)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.star,
                                  size: 14, color: AppColors.accent),
                              const SizedBox(width: 4),
                              Text(
                                lawyer.reviewCount == null ||
                                        lawyer.reviewCount == 0
                                    ? 'No ratings yet'
                                    : '${lawyer.rating?.toStringAsFixed(1) ?? '0.0'} (${lawyer.reviewCount} reviews)',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.textMedium),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (lawyer.isDemo) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3D6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Fictional sample profile only. This is not a real or verified lawyer; booking is disabled.',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF704900)),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Fee
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.currency_rupee,
                            color: AppColors.primary, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          'Rs. ${lawyer.fee?.toStringAsFixed(0) ?? 0}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary),
                        ),
                        Text(
                          ' / consultation',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.textMedium),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Details
                  _DetailSection(
                      title: 'Languages',
                      children: lawyer.languages
                          .map((l) => Text(l,
                              style: Theme.of(context).textTheme.bodyMedium))
                          .toList()),
                  _DetailSection(
                      title: 'Practice Areas',
                      children: (lawyer.practiceAreas ??
                              [lawyer.specialization])
                          .map((l) => Text(l,
                              style: Theme.of(context).textTheme.bodyMedium))
                          .toList()),
                  if (lawyer.education != null)
                    _DetailSection(title: 'Education', children: [
                      Text(lawyer.education!,
                          style: Theme.of(context).textTheme.bodyMedium)
                    ]),
                  if (lawyer.bio != null)
                    _DetailSection(title: 'About', children: [
                      Text(lawyer.bio!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.textMedium))
                    ]),
                ],
              ),
            ),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.all(20),
            child: AppNotifierBuilder<LawyerProvider>(
              notifier: LawyerProvider.instance,
              builder: (context, provider) {
                return Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: provider.isLawyerSaved(lawyer.id)
                            ? 'Saved'
                            : 'Save',
                        icon: provider.isLawyerSaved(lawyer.id)
                            ? Icons.bookmark
                            : Icons.bookmark_outline,
                        onPressed: () => provider.toggleSaveLawyer(lawyer),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppPrimaryButton(
                        label: lawyer.isDemo
                            ? 'Sample profile'
                            : 'Book Consultation',
                        icon: Icons.calendar_month,
                        onPressed: lawyer.isDemo
                            ? null
                            : onBookConsultation ??
                                () {
                                  Navigator.pop(context);
                                  Navigator.pushNamed(
                                      context, '/consultations');
                                },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: children
              .map((c) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: c,
                  ))
              .toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
