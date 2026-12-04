import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'models.dart';
import 'categories.dart';
import 'consultations.dart';
import 'saved_lawyers.dart';
import 'profile.dart';
import 'services/lawyer_provider.dart';
import 'services/consultation_provider.dart';
import 'services/auth_provider.dart';
import 'services/legal_content_provider.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  int _selectedIndex = 0;
  late PageController _pageController;

  final List<Widget> _pages = [
    const HomeDashboard(),
    const LegalCategoriesScreen(),
    const ConsultationsScreen(),
    const SavedLawyersScreen(),
    const UserProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    // Load data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LawyerProvider>().loadLawyers();
      context.read<LawyerProvider>().loadCategories();
      context.read<LawyerProvider>().loadSavedLawyers();
      context.read<ConsultationProvider>().loadConsultations();
      context.read<LegalContentProvider>().loadGuides();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _pages,
        onPageChanged: (index) => setState(() => _selectedIndex = index),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.textDark.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onItemTapped,
          height: 75,
          backgroundColor: AppColors.backgroundWhite,
          indicatorColor: AppColors.primary.withValues(alpha: 0.15),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          animationDuration: const Duration(milliseconds: 300),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              selectedIcon: Icon(Icons.category),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Consultations',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar with gradient
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
              title: Consumer<AuthProvider>(
                builder: (context, auth, _) {
                  final name = auth.user?.fullName.split(' ').first ?? 'User';
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $name!',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppColors.textWhite,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      Text(
                        'Find legal help you trust',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textWhite.withValues(alpha: 0.8),
                            ),
                      ),
                    ],
                  );
                },
              ),
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppGradients.heroGradient),
                child: Stack(
                  children: [
                    Positioned(
                      right: -50,
                      top: -50,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.textWhite.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 20,
                      bottom: 20,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.textWhite.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color:
                                  AppColors.textWhite.withValues(alpha: 0.2)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.gavel,
                                color: AppColors.textWhite, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'LegalNepal',
                              style: TextStyle(
                                  color: AppColors.textWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search bar
                  _ClientLawyerSearchBar(
                    onFilterTap: () => _showFilterSheet(context),
                  ),
                  const SizedBox(height: 24),
                  // Quick actions
                  const SizedBox(height: 24),
                  _QuickActionsRow(),
                  const SizedBox(height: 24),
                  // Categories
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Legal Categories',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/categories'),
                        child: const Text('View All',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Consumer<LawyerProvider>(
                    builder: (context, provider, _) {
                      if (provider.isLoading) {
                        return const AppLoadingIndicator(
                            message: 'Loading categories...');
                      }
                      return SizedBox(
                        height: 160,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: provider.categories.length,
                          itemBuilder: (context, index) {
                            final cat = provider.categories[index];
                            return Padding(
                              padding: EdgeInsets.only(
                                  right: index == provider.categories.length - 1
                                      ? 0
                                      : 12),
                              child: CategoryCard(
                                category: cat,
                                onTap: () {
                                  provider.setCategoryFilter(cat.title);
                                  Navigator.pushNamed(
                                      context, '/lawyer-search');
                                },
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Top Lawyers
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Top Lawyers',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/lawyer-search'),
                        child: const Text('View All',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Consumer<LawyerProvider>(
                    builder: (context, provider, _) {
                      final topLawyers = provider.allLawyers.take(4).toList();
                      if (provider.isLoading && topLawyers.isEmpty) {
                        return const AppLoadingIndicator(
                            message: 'Loading lawyers...');
                      }
                      return Column(
                        children: topLawyers
                            .map((lawyer) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: LawyerCard(
                                    lawyer: lawyer,
                                    onTap: () =>
                                        _showLawyerDetail(context, lawyer),
                                    onSave: () =>
                                        provider.toggleSaveLawyer(lawyer),
                                    isSaved: provider.isLawyerSaved(lawyer.id),
                                  ),
                                ))
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Legal Guides
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Legal Guides',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () => showLegalGuides(context),
                        child: const Text('View All',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _LegalGuidesSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FilterBottomSheet(),
    );
  }

  void _showLawyerDetail(BuildContext context, Lawyer lawyer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LawyerDetailSheet(lawyer: lawyer),
    );
  }
}

class _ClientLawyerSearchBar extends StatefulWidget {
  final VoidCallback onFilterTap;

  const _ClientLawyerSearchBar({required this.onFilterTap});

  @override
  State<_ClientLawyerSearchBar> createState() => _ClientLawyerSearchBarState();
}

class _ClientLawyerSearchBarState extends State<_ClientLawyerSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LawyerProvider>(
      builder: (context, provider, _) => AppSearchBar(
        controller: _controller,
        hintText: 'Search lawyers or describe your issue...',
        onChanged: provider.setSearchQuery,
        onClear: () {
          _controller.clear();
          provider.setSearchQuery('');
        },
        onFilterTap: widget.onFilterTap,
        onAiTap: () => Navigator.pushNamed(
          context,
          '/assistant',
          arguments: _controller.text.trim(),
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickAction(
          icon: Icons.search,
          label: 'Find Lawyer',
          color: AppColors.primary,
          onTap: () => Navigator.pushNamed(context, '/lawyer-search')),
      _QuickAction(
          icon: Icons.chat_bubble_outline,
          label: 'Consultation',
          color: AppColors.secondary,
          onTap: () => Navigator.pushNamed(context, '/consultations')),
      _QuickAction(
          icon: Icons.menu_book,
          label: 'Legal Guides',
          color: AppColors.accent,
          onTap: () => showLegalGuides(context)),
      _QuickAction(
          icon: Icons.bookmark_outline,
          label: 'Saved',
          color: const Color(0xFF8B5CF6),
          onTap: () => Navigator.pushNamed(context, '/saved-lawyers')),
    ];

    return Row(
      children: actions
          .map((action) => Expanded(
                child: Padding(
                  padding:
                      EdgeInsets.only(right: action == actions.last ? 0 : 12),
                  child: InkWell(
                    onTap: action.onTap,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: action.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: action.color.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        children: [
                          Icon(action.icon, color: action.color, size: 28),
                          const SizedBox(height: 8),
                          Text(action.label,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: action.color),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
}

class _LegalGuidesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<LegalContentProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.guides.isEmpty) {
          return const SizedBox(
              height: 120, child: Center(child: CircularProgressIndicator()));
        }
        if (provider.guides.isEmpty) {
          return Row(children: [
            Expanded(
                child: Text(
                    provider.error ??
                        'No legal guides have been published yet.',
                    style: Theme.of(context).textTheme.bodyMedium)),
            if (provider.error != null)
              IconButton(
                  onPressed: provider.loadGuides,
                  icon: const Icon(Icons.refresh)),
          ]);
        }
        final guides = provider.guides.take(6).toList();
        return SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: guides.length,
            itemBuilder: (context, index) {
              final guide = guides[index];
              return Container(
                width: 280,
                margin:
                    EdgeInsets.only(right: index == guides.length - 1 ? 0 : 12),
                child: Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => showLegalGuide(context, guide),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.menu_book,
                                color: AppColors.primary, size: 28),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            guide.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  guide.category,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.secondary),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${guide.readingTimeMins} min read',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: AppColors.textLight),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

void showLegalGuides(BuildContext context) {
  final guides = context.read<LegalContentProvider>().guides;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.8,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Legal Guides',
                style: Theme.of(sheetContext).textTheme.headlineSmall),
            const SizedBox(height: 12),
            for (final guide in guides)
              ListTile(
                leading: const Icon(Icons.menu_book, color: AppColors.primary),
                title: Text(guide.title),
                subtitle: Text(guide.category),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showLegalGuide(context, guide);
                },
              ),
          ],
        ),
      ),
    ),
  );
}

void showLegalGuide(BuildContext context, Guide guide) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.85,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(guide.category,
                style: Theme.of(sheetContext)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: AppColors.secondary)),
            const SizedBox(height: 8),
            Text(guide.title,
                style: Theme.of(sheetContext)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            if (guide.summary.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(guide.summary,
                  style: Theme.of(sheetContext).textTheme.titleMedium),
            ],
            const SizedBox(height: 20),
            SelectableText(guide.content,
                style: Theme.of(sheetContext)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(height: 1.6)),
            if (guide.authorName?.isNotEmpty == true) ...[
              const SizedBox(height: 20),
              Text('Reviewed by ${guide.authorName}',
                  style: Theme.of(sheetContext).textTheme.bodySmall),
            ],
            if (guide.sourceUrl?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Text('Source',
                  style: Theme.of(sheetContext).textTheme.titleSmall),
              SelectableText(guide.sourceUrl!,
                  style: Theme.of(sheetContext).textTheme.bodySmall),
            ],
          ]),
        ),
      ),
    ),
  );
}

class _FilterBottomSheet extends StatefulWidget {
  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  String? _selectedCategory;
  String? _selectedLocation;
  RangeValues _feeRange = const RangeValues(0, 10000);
  bool _verifiedOnly = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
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
                Text('Filters',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedCategory = null;
                      _selectedLocation = null;
                      _feeRange = const RangeValues(0, 10000);
                      _verifiedOnly = false;
                    });
                  },
                  child: const Text('Reset',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category
                  Text('Category',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'All',
                      'Family Law',
                      'Criminal Law',
                      'Property Law',
                      'Business Law',
                      'Employment Law',
                      'Civil Law',
                      'Immigration Law',
                      'Consumer Rights',
                    ]
                        .map((cat) => FilterChip(
                              label: Text(cat),
                              selected: _selectedCategory == cat ||
                                  (_selectedCategory == null && cat == 'All'),
                              onSelected: (_) => setState(() =>
                                  _selectedCategory =
                                      cat == 'All' ? null : cat),
                              selectedColor:
                                  AppColors.primary.withValues(alpha: 0.2),
                              backgroundColor: AppColors.backgroundLight,
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  // Location
                  Text('Location',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'All',
                      'Kathmandu',
                      'Pokhara',
                      'Biratnagar',
                      'Lalitpur',
                      'Bharatpur',
                      'Janakpur',
                    ]
                        .map((loc) => FilterChip(
                              label: Text(loc),
                              selected: _selectedLocation == loc ||
                                  (_selectedLocation == null && loc == 'All'),
                              onSelected: (_) => setState(() =>
                                  _selectedLocation =
                                      loc == 'All' ? null : loc),
                              selectedColor:
                                  AppColors.secondary.withValues(alpha: 0.2),
                              backgroundColor: AppColors.backgroundLight,
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  // Fee Range
                  Text(
                      'Fee Range: Rs. ${_feeRange.start.round()} - Rs. ${_feeRange.end.round()}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  RangeSlider(
                    values: _feeRange,
                    min: 0,
                    max: 10000,
                    divisions: 20,
                    activeColor: AppColors.primary,
                    onChanged: (values) => setState(() => _feeRange = values),
                  ),
                  const SizedBox(height: 24),
                  // Verified only
                  CheckboxListTile(
                    title: Text('Verified Lawyers Only',
                        style: Theme.of(context).textTheme.titleMedium),
                    value: _verifiedOnly,
                    onChanged: (value) =>
                        setState(() => _verifiedOnly = value ?? false),
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
              ),
            ),
          ),
          // Apply button
          Padding(
            padding: const EdgeInsets.all(20),
            child: AppPrimaryButton(
              label: 'Apply Filters',
              onPressed: () {
                final provider = context.read<LawyerProvider>();
                provider.setCategoryFilter(_selectedCategory);
                Navigator.pop(context);
                Navigator.pushNamed(context, '/lawyer-search');
              },
              fullWidth: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _LawyerDetailSheet extends StatelessWidget {
  final Lawyer lawyer;

  const _LawyerDetailSheet({required this.lawyer});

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
                  // Details sections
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
            child: Consumer<LawyerProvider>(
              builder: (context, provider, _) {
                final isSaved = provider.isLawyerSaved(lawyer.id);
                return Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: isSaved ? 'Saved' : 'Save',
                        icon: isSaved ? Icons.bookmark : Icons.bookmark_outline,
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
                            : () {
                                Navigator.pop(context);
                                Navigator.pushNamed(context, '/consultations');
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
