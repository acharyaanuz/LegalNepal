import 'package:flutter/material.dart';

import 'api_service.dart';
import 'models.dart';
import 'theme.dart';

class SavedLawyersScreen extends StatefulWidget {
  const SavedLawyersScreen({super.key});

  @override
  State<SavedLawyersScreen> createState() => _SavedLawyersScreenState();
}

class _SavedLawyersScreenState extends State<SavedLawyersScreen> {
  List<Map<String, dynamic>> _lawyers = [];
  List<Map<String, dynamic>> _articles = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await Future.wait([
        ApiService.instance.favouriteLawyers(),
        ApiService.instance.favouriteArticles(),
      ]);
      _lawyers = data[0];
      _articles = data[1];
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _remove(String id, {required bool article}) async {
    try {
      if (article) {
        await ApiService.instance.removeFavouriteArticle(id);
      } else {
        await ApiService.instance.removeFavouriteLawyer(id);
      }
      await _load();
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Saved'),
            backgroundColor: AppColors.primary,
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Lawyers'),
                Tab(text: 'Articles'),
              ],
            ),
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          TextButton(
                              onPressed: _load, child: const Text('Retry')),
                        ],
                      ),
                    )
                  : TabBarView(
                      children: [
                        RefreshIndicator(
                          onRefresh: _load,
                          child: _lawyers.isEmpty
                              ? ListView(
                                  children: const [
                                    SizedBox(height: 120),
                                    Center(
                                        child: Text('No saved lawyers yet.')),
                                  ],
                                )
                              : ListView.builder(
                                  itemCount: _lawyers.length,
                                  itemBuilder: (context, index) {
                                    final item = _lawyers[index];
                                    final details = Lawyer.fromApi(
                                      item['lawyer_details']
                                          as Map<String, dynamic>,
                                    );
                                    return Card(
                                      child: ListTile(
                                        leading: const CircleAvatar(
                                          child: Icon(Icons.person),
                                        ),
                                        title: Text(details.name),
                                        subtitle: Text(
                                          '${details.specialization} · ${details.location}',
                                        ),
                                        trailing: IconButton(
                                          tooltip: 'Remove saved lawyer',
                                          icon: const Icon(
                                            Icons.bookmark_remove_outlined,
                                          ),
                                          onPressed: () => _remove(
                                            item['id'].toString(),
                                            article: false,
                                          ),
                                        ),
                                        onTap: () => Navigator.pushNamed(
                                          context,
                                          '/consultations',
                                          arguments: details,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                        RefreshIndicator(
                          onRefresh: _load,
                          child: _articles.isEmpty
                              ? ListView(
                                  children: const [
                                    SizedBox(height: 120),
                                    Center(
                                        child: Text('No saved articles yet.')),
                                  ],
                                )
                              : ListView.builder(
                                  itemCount: _articles.length,
                                  itemBuilder: (context, index) {
                                    final item = _articles[index];
                                    final article = item['article_details']
                                        as Map<String, dynamic>;
                                    return Card(
                                      child: ListTile(
                                        leading:
                                            const Icon(Icons.article_outlined),
                                        title: Text(
                                          article['title']?.toString() ??
                                              'Article',
                                        ),
                                        subtitle: Text(
                                          article['summary']?.toString() ?? '',
                                        ),
                                        trailing: IconButton(
                                          tooltip: 'Remove saved article',
                                          icon: const Icon(
                                            Icons.bookmark_remove_outlined,
                                          ),
                                          onPressed: () => _remove(
                                            item['id'].toString(),
                                            article: true,
                                          ),
                                        ),
                                        onTap: () => Navigator.pushNamed(
                                          context,
                                          '/article',
                                          arguments:
                                              article['slug']?.toString(),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
        ),
      );
}
