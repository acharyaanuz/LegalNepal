import 'package:flutter/material.dart';

import 'theme.dart';
import 'models.dart';
import 'api_service.dart';

class LegalCategoriesScreen extends StatefulWidget {
  const LegalCategoriesScreen({super.key});

  @override
  State<LegalCategoriesScreen> createState() => _LegalCategoriesScreenState();
}

class _LegalCategoriesScreenState extends State<LegalCategoriesScreen> {
  List<Category> _categories = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _categories = await ApiService.instance.categories();
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Map category titles to icon data
  IconData _getIconForCategory(String title) {
    switch (title) {
      case 'Family Law':
        return Icons.family_restroom;
      case 'Criminal Law':
        return Icons.gavel;
      case 'Property & Land Law':
        return Icons.home_work;
      case 'Business & Corporate':
        return Icons.business_center;
      case 'Employment Law':
        return Icons.work;
      case 'Civil Law':
        return Icons.article;
      case 'Immigration Law':
        return Icons.flight_takeoff;
      case 'Consumer Rights':
        return Icons.shopping_cart;
      default:
        return Icons.folder;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Legal Categories')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      TextButton(
                        onPressed: _loadCategories,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _categories.isEmpty
                  ? const Center(
                      child: Text('No legal categories have been added yet.'),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 3 / 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: _categories.length,
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                // Open published legal articles for this category.
                                Navigator.pushNamed(
                                  context,
                                  '/articles',
                                  arguments: cat.id,
                                );
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _getIconForCategory(cat.title),
                                    size: 48,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    cat.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    cat.description ?? '',
                                    style: const TextStyle(fontSize: 12),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
