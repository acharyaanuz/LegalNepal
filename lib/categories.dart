import 'package:flutter/material.dart';
import 'widgets/app_notifier_builder.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'services/lawyer_provider.dart';

class LegalCategoriesScreen extends StatefulWidget {
  const LegalCategoriesScreen({super.key});

  @override
  State<LegalCategoriesScreen> createState() => _LegalCategoriesScreenState();
}

class _LegalCategoriesScreenState extends State<LegalCategoriesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      LawyerProvider.instance.loadCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Legal Categories',
        showBackButton: true,
      ),
      body: AppNotifierBuilder<LawyerProvider>(
        notifier: LawyerProvider.instance,
        builder: (context, provider) {
          if (provider.isLoading && provider.categories.isEmpty) {
            return const AppLoadingIndicator(message: 'Loading categories...');
          }

          if (provider.categories.isEmpty) {
            return AppEmptyState(
              icon: Icons.category_outlined,
              title: 'No Categories Found',
              message: 'Legal categories will appear here once loaded.',
              action: AppPrimaryButton(
                label: 'Retry',
                onPressed: () => provider.loadCategories(),
                fullWidth: false,
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Explore legal topics to find the right lawyer for your needs',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textMedium),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.1,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: provider.categories.length,
                    itemBuilder: (context, index) {
                      final cat = provider.categories[index];
                      return CategoryCard(
                        category: cat,
                        onTap: () {
                          provider.setCategoryFilter(cat.title);
                          Navigator.pushNamed(context, '/lawyer-search');
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
