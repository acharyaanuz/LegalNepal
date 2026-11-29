import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'models.dart';
import 'services/lawyer_provider.dart';

class SavedLawyersScreen extends StatefulWidget {
  const SavedLawyersScreen({super.key});

  @override
  State<SavedLawyersScreen> createState() => _SavedLawyersScreenState();
}

class _SavedLawyersScreenState extends State<SavedLawyersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LawyerProvider>().loadSavedLawyers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Saved Lawyers',
        showBackButton: true,
      ),
      body: Consumer<LawyerProvider>(
        builder: (context, provider, _) {
          if (provider.savedLawyers.isEmpty) {
            return AppEmptyState(
              icon: Icons.bookmark_outline,
              title: 'No Saved Lawyers',
              message: 'Save lawyers you like to find them easily later.',
              action: AppPrimaryButton(
                label: 'Find Lawyers',
                onPressed: () => Navigator.pushNamed(context, '/lawyer-search'),
                fullWidth: false,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadSavedLawyers(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.savedLawyers.length,
              itemBuilder: (context, index) {
                final lawyer = provider.savedLawyers[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SavedLawyerCard(
                    lawyer: lawyer,
                    onUnsave: () => provider.toggleSaveLawyer(lawyer),
                    onConsult: () {
                      Navigator.pushNamed(context, '/consultations');
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _SavedLawyerCard extends StatelessWidget {
  final Lawyer lawyer;
  final VoidCallback onUnsave;
  final VoidCallback onConsult;

  const _SavedLawyerCard({
    required this.lawyer,
    required this.onUnsave,
    required this.onConsult,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showLawyerDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar with save indicator
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    backgroundImage: lawyer.avatarUrl.isNotEmpty ? NetworkImage(lawyer.avatarUrl) : null,
                    child: lawyer.avatarUrl.isEmpty
                        ? Text(
                            lawyer.name.split(' ').map((n) => n[0]).take(2).join(),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
                          )
                        : null,
                  ),
                  if (lawyer.verified)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.backgroundWhite, width: 2),
                        ),
                        child: const Icon(Icons.verified, size: 12, color: AppColors.textWhite),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lawyer.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.bookmark, size: 16, color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: AppColors.accent),
                        const SizedBox(width: 4),
                        Text(
                          '${lawyer.experienceYears} years exp',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMedium),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.location_on, size: 14, color: AppColors.textLight),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            lawyer.location,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMedium),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _ChipLabel(label: lawyer.specialization, color: AppColors.secondary),
                        if (lawyer.languages.isNotEmpty)
                          _ChipLabel(label: lawyer.languages.first, color: AppColors.accent),
                      ],
                    ),
                  ],
                ),
              ),
              // Actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    lawyer.fee != null ? 'Rs. ${lawyer.fee!.toStringAsFixed(0)}' : 'Contact for fee',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text('/consultation', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textLight)),
                  const SizedBox(height: 12),
                  AppPrimaryButton(
                    label: 'Consult',
                    icon: Icons.chat_bubble_outline,
                    onPressed: onConsult,
                    fullWidth: false,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: onUnsave,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                    child: const Text('Remove', style: TextStyle(fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLawyerDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LawyerDetailSheet(
        lawyer: lawyer,
        onUnsave: onUnsave,
        onConsult: onConsult,
      ),
    );
  }
}

class _ChipLabel extends StatelessWidget {
  final String label;
  final Color color;

  const _ChipLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: color),
      ),
    );
  }
}

class _LawyerDetailSheet extends StatelessWidget {
  final Lawyer lawyer;
  final VoidCallback onUnsave;
  final VoidCallback onConsult;

  const _LawyerDetailSheet({
    required this.lawyer,
    required this.onUnsave,
    required this.onConsult,
  });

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
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        backgroundImage: lawyer.avatarUrl.isNotEmpty ? NetworkImage(lawyer.avatarUrl) : null,
                        child: lawyer.avatarUrl.isEmpty
                            ? Text(
                                lawyer.name.split(' ').map((n) => n[0]).take(2).join(),
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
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
                                  child: Text(lawyer.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                                ),
                                if (lawyer.verified)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.verified, size: 12, color: AppColors.textWhite),
                                        SizedBox(width: 4),
                                        Text('Verified', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textWhite)),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(lawyer.specialization, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.secondary, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: AppColors.accent),
                                const SizedBox(width: 4),
                                Text('${lawyer.experienceYears} years experience', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMedium)),
                                const SizedBox(width: 16),
                                const Icon(Icons.location_on, size: 14, color: AppColors.textLight),
                                const SizedBox(width: 4),
                                Text(lawyer.location, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMedium)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.currency_rupee, color: AppColors.primary, size: 24),
                        const SizedBox(width: 8),
                        Text('Rs. ${lawyer.fee?.toStringAsFixed(0) ?? 0}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary)),
                        Text(' / consultation', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMedium)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _DetailSection(title: 'Languages', children: lawyer.languages.map((l) => Text(l, style: Theme.of(context).textTheme.bodyMedium)).toList()),
                  _DetailSection(title: 'Practice Areas', children: (lawyer.practiceAreas ?? [lawyer.specialization]).map((l) => Text(l, style: Theme.of(context).textTheme.bodyMedium)).toList()),
                  if (lawyer.education != null)
                    _DetailSection(title: 'Education', children: [Text(lawyer.education!, style: Theme.of(context).textTheme.bodyMedium)]),
                  if (lawyer.bio != null)
                    _DetailSection(title: 'About', children: [Text(lawyer.bio!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMedium))]),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: AppSecondaryButton(
                    label: 'Saved',
                    icon: Icons.bookmark,
                    onPressed: () {
                      Navigator.pop(context);
                      onUnsave();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppPrimaryButton(
                    label: 'Book Consultation',
                    icon: Icons.calendar_month,
                    onPressed: () {
                      Navigator.pop(context);
                      onConsult();
                    },
                  ),
                ),
              ],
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
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: children.map((c) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppColors.backgroundLight, borderRadius: BorderRadius.circular(8)),
            child: c,
          )).toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}