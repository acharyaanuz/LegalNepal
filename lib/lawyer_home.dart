import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'models.dart';
import 'services/auth_provider.dart';
import 'services/consultation_provider.dart';
import 'messages.dart';

class LawyerHomeScreen extends StatefulWidget {
  const LawyerHomeScreen({super.key});

  @override
  State<LawyerHomeScreen> createState() => _LawyerHomeScreenState();
}

class _LawyerHomeScreenState extends State<LawyerHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConsultationProvider>().loadConsultations();
      context.read<ConsultationProvider>().loadLawyerDashboardStats();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final rawLawyerName = user?.fullName.trim() ?? '';
    final lawyerName = rawLawyerName.isEmpty
        ? 'Lawyer'
        : '${rawLawyerName[0].toUpperCase()}${rawLawyerName.substring(1)}';

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, $lawyerName'),
        backgroundColor: AppColors.primary,
        actions: [
          Consumer<ConsultationProvider>(
            builder: (context, provider, _) {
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
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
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
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/lawyer-profile'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              final nav = Navigator.of(context);
              await auth.logout();
              if (!mounted) return;
              nav.pushNamedAndRemoveUntil('/login', (route) => false);
            },
          ),
        ],
      ),
      body: Consumer<ConsultationProvider>(
        builder: (context, provider, _) {
          final consultations = provider.consultations;
          final stats = provider.dashboardStats;
          final pendingCount = stats['pending'] ??
              consultations.where((c) => c.status == 'pending').length;
          final activeCount = stats['accepted'] ??
              consultations.where((c) => c.status == 'accepted').length;
          final completedCount = stats['completed'] ??
              consultations.where((c) => c.status == 'completed').length;

          return Column(
            children: [
              // Stats bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                decoration: const BoxDecoration(
                  gradient: AppGradients.heroGradient,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Practice overview',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _StatCard(
                            title: 'Pending',
                            count: pendingCount,
                            color: AppColors.pending,
                            icon: Icons.pending_actions),
                        const SizedBox(width: 10),
                        _StatCard(
                            title: 'Active',
                            count: activeCount,
                            color: AppColors.secondary,
                            icon: Icons.chat_bubble_outline),
                        const SizedBox(width: 10),
                        _StatCard(
                            title: 'Completed',
                            count: completedCount,
                            color: AppColors.success,
                            icon: Icons.check_circle_outline),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.label,
                indicatorWeight: 3,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textLight,
                labelStyle:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                unselectedLabelStyle:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                dividerColor: AppColors.borderLight,
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Pending'),
                  Tab(text: 'Active'),
                  Tab(text: 'Past'),
                ],
              ),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    _LawyerConsultationList(statusFilter: null),
                    _LawyerConsultationList(statusFilter: 'pending'),
                    _LawyerConsultationList(statusFilter: 'accepted'),
                    _LawyerConsultationList(
                        statusFilter: 'completed,cancelled,rejected'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.backgroundWhite.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppColors.backgroundWhite.withValues(alpha: 0.22)),
        ),
        child: Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.textWhite, size: 17),
            ),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textWhite),
            ),
            Text(
              title,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textWhite.withValues(alpha: 0.8)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LawyerConsultationList extends StatelessWidget {
  final String? statusFilter;

  const _LawyerConsultationList({this.statusFilter});

  @override
  Widget build(BuildContext context) {
    return Consumer<ConsultationProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.consultations.isEmpty) {
          return const AppLoadingIndicator(message: 'Loading requests...');
        }

        List<Consultation> filtered = provider.consultations;
        if (statusFilter != null) {
          final statuses = statusFilter!.split(',');
          filtered = provider.consultations
              .where((c) =>
                  statuses.contains(c.status) ||
                  (c.status == 'pending' && statuses.contains('requested')))
              .toList();
        }

        if (filtered.isEmpty) {
          return const AppEmptyState(
            icon: Icons.gavel,
            title: 'No Consultation Requests',
            message: 'Incoming client consultation requests will appear here.',
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadConsultations(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final item = filtered[index];
              return _LawyerConsultationCard(consultation: item);
            },
          ),
        );
      },
    );
  }
}

class _LawyerConsultationCard extends StatelessWidget {
  final Consultation consultation;

  const _LawyerConsultationCard({required this.consultation});

  Future<void> _update(BuildContext context, String status,
      {String? notes}) async {
    final provider = context.read<ConsultationProvider>();
    final ok = await provider.updateConsultationStatus(
      consultation.id,
      status: status,
      lawyerNotes: notes,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? 'Consultation ${status == 'accepted' ? 'accepted' : status == 'rejected' ? 'declined' : 'completed'}'
          : provider.error ?? 'Unable to update consultation'),
      backgroundColor: ok ? AppColors.success : AppColors.error,
    ));
    if (ok) {
      provider.loadLawyerDashboardStats();
    }
  }

  Future<void> _complete(BuildContext context) async {
    final controller = TextEditingController();
    final notes = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Complete consultation'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration:
              const InputDecoration(labelText: 'Lawyer notes (optional)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text('Complete')),
        ],
      ),
    );
    controller.dispose();
    if (notes != null && context.mounted) {
      await _update(context, 'completed', notes: notes);
    }
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _LawyerConsultationDetailsSheet(
        consultation: consultation,
        onAccept: consultation.status == 'pending'
            ? () {
                Navigator.pop(sheetContext);
                _update(context, 'accepted');
              }
            : null,
        onDecline: consultation.status == 'pending'
            ? () {
                Navigator.pop(sheetContext);
                _update(context, 'rejected');
              }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = consultation.getStatusColor();
    final requestedDate = consultation.preferredDate.toLocal();
    final category = formatConsultationCategory(consultation.category);
    final note = consultation.notes?.trim();
    final displayNote = note != null &&
            note.isNotEmpty &&
            note.toLowerCase() != consultation.category.trim().toLowerCase()
        ? note
        : null;
    final clientName = consultation.clientName?.trim();
    final clientInitial = clientName?.isNotEmpty == true
        ? clientName![0].toUpperCase()
        : 'C';
    final isOnline = consultation.method.toLowerCase() == 'online';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: AppColors.backgroundWhite,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        onTap: () => _showDetails(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      category,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 6),
                    decoration: AppDecorations.statusBadge(statusColor),
                    child: Text(
                      consultation.getStatusLabel(),
                      style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.09),
                    child: Text(
                      clientInitial,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      clientName?.isNotEmpty == true
                          ? clientName!
                          : 'Client request',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _LawyerConsultationMeta(
                    icon: Icons.calendar_today_outlined,
                    label: DateFormat('d MMM yyyy').format(requestedDate),
                  ),
                  _LawyerConsultationMeta(
                    icon: isOnline
                        ? Icons.videocam_outlined
                        : Icons.location_on_outlined,
                    label: isOnline ? 'Online consultation' : 'In person',
                  ),
                ],
              ),
              if (displayNote != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CLIENT NOTE',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textMedium,
                              letterSpacing: 0.7,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayNote,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textDark,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
              if (consultation.status == 'pending' ||
                  consultation.status == 'accepted') ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (consultation.status == 'accepted')
                      ElevatedButton.icon(
                        onPressed:
                            context.watch<ConsultationProvider>().isSubmitting
                                ? null
                                : () => _complete(context),
                        icon: const Icon(Icons.check),
                        label: const Text('Complete'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success),
                      ),
                    if (consultation.status == 'pending')
                      OutlinedButton.icon(
                        onPressed: () => _showDetails(context),
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: const Text('Review request'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.35)),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LawyerConsultationMeta extends StatelessWidget {
  final IconData icon;
  final String label;

  const _LawyerConsultationMeta({required this.icon, required this.label});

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

class _LawyerConsultationDetailsSheet extends StatelessWidget {
  final Consultation consultation;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  const _LawyerConsultationDetailsSheet({
    required this.consultation,
    this.onAccept,
    this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final localDate = consultation.preferredDate.toLocal();
    final statusColor = consultation.getStatusColor();
    final description = consultation.notes?.trim() ?? '';

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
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
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Consultation request',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  )),
                      const SizedBox(height: 4),
                      Text(consultation.category,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.secondary,
                                  )),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: AppDecorations.statusBadge(statusColor),
                  child: Text(consultation.getStatusLabel(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      )),
                ),
                IconButton(
                  tooltip: 'Close details',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _RequestDetailSection(
                  icon: Icons.person_outline,
                  title: 'Client',
                  child: Text(
                    consultation.clientName?.trim().isNotEmpty == true
                        ? consultation.clientName!.trim()
                        : 'Client',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                _RequestDetailSection(
                  icon: Icons.folder_outlined,
                  title: 'Legal matter',
                  child: Text(
                    consultation.category,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                _RequestDetailSection(
                  icon: Icons.description_outlined,
                  title: 'Client description',
                  child: Text(
                    description.isEmpty
                        ? 'The client did not add a description.'
                        : description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                          color: description.isEmpty
                              ? AppColors.textLight
                              : AppColors.textDark,
                        ),
                  ),
                ),
                _RequestDetailSection(
                  icon: Icons.event_outlined,
                  title: 'Preferred appointment',
                  child: Text(
                    '${localDate.day}/${localDate.month}/${localDate.year} at ${localDate.hour.toString().padLeft(2, '0')}:${localDate.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                _RequestDetailSection(
                  icon: consultation.method == 'online'
                      ? Icons.video_call_outlined
                      : Icons.location_on_outlined,
                  title: 'Meeting method',
                  child: Text(
                    consultation.method == 'online' ? 'Online' : 'In person',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (consultation.createdAt != null)
                  _RequestDetailSection(
                    icon: Icons.schedule_outlined,
                    title: 'Request received',
                    child: Text(
                      _formatDateTime(consultation.createdAt!.toLocal()),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
          if (onAccept != null && onDecline != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onDecline,
                        icon: const Icon(Icons.close),
                        label: const Text('Decline'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onAccept,
                        icon: const Icon(Icons.check),
                        label: const Text('Accept request'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textWhite,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) =>
      '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class _RequestDetailSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _RequestDetailSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.textMedium,
                            fontWeight: FontWeight.w600,
                          )),
                  const SizedBox(height: 5),
                  child,
                ],
              ),
            ),
          ],
        ),
      );
}
