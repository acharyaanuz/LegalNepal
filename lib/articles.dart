import 'package:flutter/material.dart';

import 'api_service.dart';
import 'models.dart';
import 'theme.dart';

class ArticlesScreen extends StatefulWidget {
  const ArticlesScreen({super.key});

  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  List<Guide> _articles = [];
  bool _loading = true;
  bool _loaded = false;
  String? _error;
  String? _category;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      _category = ModalRoute.of(context)?.settings.arguments as String?;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _articles = await ApiService.instance.articles(category: _category);
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save(Guide article) async {
    try {
      await ApiService.instance.addFavouriteArticle(article.id);
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Article saved.')));
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Legal information'),
          backgroundColor: AppColors.primary,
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
                : _articles.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                              'No published articles yet. Check back later.'),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _articles.length,
                          itemBuilder: (context, index) {
                            final article = _articles[index];
                            return Card(
                              child: ExpansionTile(
                                title: Text(article.title),
                                subtitle: Text(
                                  '${article.category} · ${article.readingTimeMins} min read\n${article.summary}',
                                ),
                                trailing: IconButton(
                                  tooltip: 'Save article',
                                  onPressed: () => _save(article),
                                  icon: const Icon(Icons.bookmark_add_outlined),
                                ),
                                childrenPadding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: SelectableText(article.content),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
      );
}

class ArticleDetailScreen extends StatefulWidget {
  const ArticleDetailScreen({super.key});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  Guide? _article;
  bool _loading = true;
  String? _error;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final slug = ModalRoute.of(context)?.settings.arguments as String?;
    if (slug == null) {
      _error = 'Article not found.';
      _loading = false;
    } else {
      _load(slug);
    }
  }

  Future<void> _load(String slug) async {
    try {
      _article = await ApiService.instance.article(slug);
    } on ApiException catch (error) {
      _error = error.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    try {
      await ApiService.instance.addFavouriteArticle(_article!.id);
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Article saved.')));
    } on ApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Legal information'),
          backgroundColor: AppColors.primary,
          actions: [
            if (_article != null)
              IconButton(
                tooltip: 'Save article',
                onPressed: _save,
                icon: const Icon(Icons.bookmark_add_outlined),
              ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _article!.title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_article!.category} · ${_article!.readingTimeMins} min read',
                        ),
                        const SizedBox(height: 20),
                        SelectableText(_article!.content),
                      ],
                    ),
                  ),
      );
}
