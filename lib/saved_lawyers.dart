import 'package:flutter/material.dart';
import 'widgets/app_notifier_builder.dart';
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
      if (!mounted) return;
      LawyerProvider.instance.loadSavedLawyers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Saved Lawyers',
        showBackButton: true,
      ),
      body: AppNotifierBuilder<LawyerProvider>(
        notifier: LawyerProvider.instance,
        builder: (context, provider) {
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
      elevation: 1,
      shadowColor: AppColors.primary.withValues(alpha: 0.06),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.08)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showLawyerDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                    backgroundImage: lawyer.avatarUrl.isNotEmpty
                        ? NetworkImage(lawyer.avatarUrl)
                        : null,
                    child: lawyer.avatarUrl.isEmpty
                        ? Text(
                            _initials(lawyer.name),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                lawyer.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (lawyer.isDemo) ...[
                              const SizedBox(width: 5),
                              const _ChipLabel(
                                  label: 'SAMPLE', color: AppColors.warning),
                            ],
                            if (lawyer.verified) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.verified,
                                  size: 17, color: AppColors.secondary),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          lawyer.specialization,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        if (lawyer.isDemo)
                          const Text(
                            'Fictional sample · not a real lawyer',
                            style: TextStyle(
                                fontSize: 10,
                                color: AppColors.error,
                                fontWeight: FontWeight.w600),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Remove from saved lawyers',
                    onPressed: onUnsave,
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.error.withValues(alpha: 0.08),
                      foregroundColor: AppColors.error,
                    ),
                    icon: const Icon(Icons.bookmark_remove_outlined, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _MetaItem(
                    icon: Icons.work_outline,
                    label: '${lawyer.experienceYears} years experience',
                  ),
                  _MetaItem(
                    icon: Icons.location_on_outlined,
                    label: lawyer.location,
                  ),
                  _MetaItem(
                    icon: Icons.star_rounded,
                    label: lawyer.reviewCount == null || lawyer.reviewCount == 0
                        ? 'No reviews yet'
                        : '${lawyer.rating?.toStringAsFixed(1) ?? '0.0'} · ${lawyer.reviewCount} reviews',
                    iconColor: AppColors.accent,
                  ),
                ],
              ),
              if (lawyer.languages.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: lawyer.languages
                      .take(3)
                      .map((language) => _ChipLabel(
                            label: language,
                            color: AppColors.accent,
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 14),
              Divider(
                  height: 1,
                  color: AppColors.borderLight.withValues(alpha: 0.8)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lawyer.fee != null
                              ? 'Rs. ${lawyer.fee!.toStringAsFixed(0)}'
                              : 'Contact for fee',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                        ),
                        Text(
                          'per consultation',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.textLight,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: lawyer.isDemo ? null : onConsult,
                    icon: Icon(
                        lawyer.isDemo
                            ? Icons.info_outline
                            : Icons.chat_bubble_outline,
                        size: 18),
                    label: Text(lawyer.isDemo ? 'Sample' : 'Consult'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.textWhite,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    final initials = parts.take(2).map((part) => part[0].toUpperCase()).join();
    return initials.isEmpty ? '?' : initials;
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

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;

  const _MetaItem({
    required this.icon,
    required this.label,
    this.iconColor = AppColors.textLight,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 5),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 190),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMedium,
                ),
          ),
        ),
      ],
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
        style:
            TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: color),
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
                                  child: Text(lawyer.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold)),
                                ),
                                if (lawyer.verified)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(6)),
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
                            Text(lawyer.specialization,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        color: AppColors.secondary,
                                        fontWeight: FontWeight.w500)),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.star,
                                    size: 14, color: AppColors.accent),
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
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.currency_rupee,
                            color: AppColors.primary, size: 24),
                        const SizedBox(width: 8),
                        Text('Rs. ${lawyer.fee?.toStringAsFixed(0) ?? 0}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary)),
                        Text(' / consultation',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textMedium)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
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
                    label:
                        lawyer.isDemo ? 'Sample profile' : 'Book Consultation',
                    icon: Icons.calendar_month,
                    onPressed: lawyer.isDemo
                        ? null
                        : () {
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
                        borderRadius: BorderRadius.circular(8)),
                    child: c,
                  ))
              .toList(),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
