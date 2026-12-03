import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'models.dart';
import 'services/auth_provider.dart';
import 'services/consultation_provider.dart';

class LawyerHomeScreen extends StatefulWidget {
  const LawyerHomeScreen({super.key});

  @override
  State<LawyerHomeScreen> createState() => _LawyerHomeScreenState();
}

class _LawyerHomeScreenState extends State<LawyerHomeScreen> with SingleTickerProviderStateMixin {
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
    final lawyerName = user?.fullName ?? 'Lawyer';

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, $lawyerName'),
        backgroundColor: AppColors.primary,
        actions: [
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
          final pendingCount = stats['pending'] ?? consultations.where((c) => c.status == 'pending').length;
          final activeCount = stats['accepted'] ?? consultations.where((c) => c.status == 'accepted').length;
          final completedCount = stats['completed'] ?? consultations.where((c) => c.status == 'completed').length;

          return Column(
            children: [
              // Stats bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  gradient: AppGradients.heroGradient,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    _StatCard(title: 'Pending', count: pendingCount, color: AppColors.pending, icon: Icons.pending_actions),
                    const SizedBox(width: 12),
                    _StatCard(title: 'Active', count: activeCount, color: AppColors.secondary, icon: Icons.chat),
                    const SizedBox(width: 12),
                    _StatCard(title: 'Completed', count: completedCount, color: AppColors.success, icon: Icons.check_circle_outline),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textLight,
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
                    _LawyerConsultationList(statusFilter: 'completed,cancelled,rejected'),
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
          color: AppColors.backgroundWhite.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.backgroundWhite.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.textWhite, size: 20),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textWhite),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 11, color: AppColors.textWhite.withValues(alpha: 0.8)),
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
          filtered = provider.consultations.where((c) => statuses.contains(c.status) || (c.status == 'pending' && statuses.contains('requested'))).toList();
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

  Future<void> _update(BuildContext context, String status, {String? notes}) async {
    final provider = context.read<ConsultationProvider>();
    final ok = await provider.updateConsultationStatus(
      consultation.id,
      status: status,
      lawyerNotes: notes,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? 'Consultation ${status == 'accepted' ? 'accepted' : status == 'rejected' ? 'declined' : 'completed'}' : provider.error ?? 'Unable to update consultation'),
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
          decoration: const InputDecoration(labelText: 'Lawyer notes (optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, controller.text), child: const Text('Complete')),
        ],
      ),
    );
    controller.dispose();
    if (notes != null && context.mounted) await _update(context, 'completed', notes: notes);
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = consultation.getStatusColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    consultation.category,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: AppDecorations.statusBadge(statusColor),
                  child: Text(
                    consultation.getStatusLabel(),
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: AppColors.textMedium),
                const SizedBox(width: 6),
                Text(
                  'Client Request',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                const Icon(Icons.calendar_today, size: 14, color: AppColors.textLight),
                const SizedBox(width: 4),
                Text(
                  '${consultation.preferredDate.day}/${consultation.preferredDate.month}/${consultation.preferredDate.year}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            if (consultation.notes != null && consultation.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${consultation.notes}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMedium),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (consultation.status == 'pending' || consultation.status == 'accepted') ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (consultation.status == 'accepted')
                    ElevatedButton.icon(
                      onPressed: context.watch<ConsultationProvider>().isSubmitting ? null : () => _complete(context),
                      icon: const Icon(Icons.check),
                      label: const Text('Complete'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    ),
                  if (consultation.status == 'pending') ...[
                  OutlinedButton(
                    onPressed: context.watch<ConsultationProvider>().isSubmitting ? null : () => _update(context, 'rejected'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                    child: const Text('Decline'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: context.watch<ConsultationProvider>().isSubmitting ? null : () => _update(context, 'accepted'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    child: const Text('Accept'),
                  ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
