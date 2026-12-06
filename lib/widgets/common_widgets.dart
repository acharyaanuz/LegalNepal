import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models.dart';
import '../theme.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final Color? backgroundColor;

  const AppTopBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.actions,
    this.backgroundColor,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      automaticallyImplyLeading: showBackButton,
      actions: actions,
      backgroundColor: backgroundColor,
    );
  }
}

class AppLoadingIndicator extends StatelessWidget {
  final String message;

  const AppLoadingIndicator({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textLight),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMedium,
                  ),
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class AppPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool fullWidth;
  final IconData? icon;
  final bool isLoading;

  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.fullWidth = true,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton.icon(
      onPressed: isLoading ? null : onPressed,
      icon: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon ?? Icons.arrow_forward),
      label: Text(label),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class AppSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool fullWidth;
  final IconData? icon;

  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.fullWidth = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final int? maxLines;
  final bool enabled;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.textInputAction,
    this.onChanged,
    this.maxLines = 1,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      textInputAction: textInputAction,
      onChanged: onChanged,
      maxLines: maxLines,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

class AppSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;
  final VoidCallback? onAiTap;

  const AppSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onClear,
    this.onFilterTap,
    this.onAiTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onAiTap != null)
              IconButton(
                tooltip: 'Ask AI to find a lawyer',
                icon: const Icon(Icons.auto_awesome),
                color: AppColors.secondary,
                onPressed: onAiTap,
              ),
            if (controller.text.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: onClear,
              ),
            if (onFilterTap != null)
              IconButton(
                icon: const Icon(Icons.tune),
                onPressed: onFilterTap,
              ),
          ],
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  static IconData _getIconForCategory(String title) {
    final normalized = title.toLowerCase().trim();
    if (normalized.contains('family')) return Icons.home_outlined;
    if (normalized.contains('criminal')) return Icons.gavel_outlined;
    if (normalized.contains('property') || normalized.contains('land')) return Icons.real_estate_agent_outlined;
    if (normalized.contains('business') || normalized.contains('corporate')) return Icons.business_outlined;
    if (normalized.contains('employment') || normalized.contains('labour') || normalized.contains('labor')) return Icons.work_outline;
    if (normalized.contains('civil')) return Icons.balance_outlined;
    if (normalized.contains('immigration')) return Icons.flight_takeoff_outlined;
    if (normalized.contains('consumer')) return Icons.shopping_bag_outlined;
    return Icons.category_outlined;
  }

  static Color _getColorForCategory(String title) {
    final normalized = title.toLowerCase().trim();
    if (normalized.contains('family')) return const Color(0xFFEC4899); // pink
    if (normalized.contains('criminal')) return const Color(0xFFEF4444); // red
    if (normalized.contains('property') || normalized.contains('land')) return const Color(0xFF8B5CF6); // purple
    if (normalized.contains('business') || normalized.contains('corporate')) return const Color(0xFF3B82F6); // blue
    if (normalized.contains('employment') || normalized.contains('labour') || normalized.contains('labor')) return const Color(0xFF10B981); // green
    if (normalized.contains('civil')) return const Color(0xFF6366F1); // indigo
    if (normalized.contains('immigration')) return const Color(0xFFF59E0B); // amber
    if (normalized.contains('consumer')) return const Color(0xFF06B6D4); // cyan
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final icon = _getIconForCategory(category.title);
    final color = _getColorForCategory(category.title);

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shadowColor: color.withValues(alpha: 0.2),
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.1),
                color.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 28, color: color),
                ),
                const SizedBox(height: 10),
                Text(
                  category.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ConsultationCard extends StatelessWidget {
  final Consultation consultation;
  final VoidCallback onTap;
  final VoidCallback? onAction;

  const ConsultationCard({
    super.key,
    required this.consultation,
    required this.onTap,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = consultation.getStatusColor();
    final category = formatConsultationCategory(consultation.category);
    final lawyerName = consultation.lawyer?.name ?? consultation.lawyerName;
    final dateLabel = DateFormat('EEE, d MMM yyyy')
        .format(consultation.preferredDate);
    final isOnline = consultation.method.toLowerCase() == 'online';
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      category,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      consultation.getStatusLabel(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              if (lawyerName != null && lawyerName.trim().isNotEmpty) ...[
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(Icons.person_outline,
                        size: 16, color: AppColors.textMedium),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'With ${lawyerName.trim()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMedium,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _ConsultationMeta(
                    icon: Icons.calendar_today_outlined,
                    label: dateLabel,
                  ),
                  _ConsultationMeta(
                    icon: isOnline
                        ? Icons.videocam_outlined
                        : Icons.location_on_outlined,
                    label: isOnline ? 'Online' : 'In person',
                  ),
                ],
              ),
              if (onAction != null) ...[
                const SizedBox(height: 10),
                const Divider(height: 1),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onAction,
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Cancel request'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textMedium,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                      textStyle: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String formatConsultationCategory(String value) {
  final normalized = value.trim().toLowerCase();
  if (normalized.isEmpty) return 'General Legal Help';
  const labels = {
    'family': 'Family Law',
    'criminal': 'Criminal Law',
    'property': 'Property & Land Law',
    'business': 'Business & Corporate',
    'employment': 'Employment Law',
    'civil': 'Civil Law',
    'immigration': 'Immigration Law',
    'consumer': 'Consumer Rights',
    'general': 'General Legal Help',
  };
  if (labels.containsKey(normalized)) return labels[normalized]!;
  return value
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .map(
        (word) =>
            '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}

class _ConsultationMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ConsultationMeta({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textMedium),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textMedium,
                fontSize: 11,
              ),
        ),
      ],
    );
  }
}

class LawyerCard extends StatelessWidget {
  final Lawyer lawyer;
  final VoidCallback onTap;
  final VoidCallback onSave;
  final bool isSaved;

  const LawyerCard({
    super.key,
    required this.lawyer,
    required this.onTap,
    required this.onSave,
    required this.isSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Text(
            lawyer.name.isEmpty ? '?' : lawyer.name[0].toUpperCase(),
          ),
        ),
        title: Row(children: [
          Expanded(
              child: Text(lawyer.name,
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (lawyer.isDemo) const _DemoProfileBadge(),
        ]),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${lawyer.specialization} • ${lawyer.location}',
                maxLines: 1, overflow: TextOverflow.ellipsis),
            if (lawyer.isDemo)
              const Text('SAMPLE ONLY · NOT A REAL LAWYER',
                  style: TextStyle(
                      fontSize: 9,
                      color: AppColors.error,
                      fontWeight: FontWeight.w700)),
          ],
        ),
        trailing: IconButton(
          onPressed: onSave,
          icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_outline),
        ),
      ),
    );
  }
}

class _DemoProfileBadge extends StatelessWidget {
  const _DemoProfileBadge();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3D6),
          borderRadius: BorderRadius.circular(5),
        ),
        child: const Text(
          'SAMPLE',
          style: TextStyle(
            color: Color(0xFF8A5A00),
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
