import 'package:flutter/material.dart';

import '../../data/models/news_model.dart';
import '../../data/services/news_api_service.dart';
import '../widgets/headline_slider.dart';
import '../widgets/article_list_item.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NewsApiService _newsApiService = NewsApiService();

  late Future<List<Articles>> _headlineFuture;
  late Future<List<Articles>> _everythingFuture;

  final TextEditingController _searchController = TextEditingController();
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    _headlineFuture = _newsApiService.fetchTopHeadlines();
    _everythingFuture = _newsApiService.fetchEverything();
  }

  void _onSearch() {
    setState(() {
      _currentQuery = _searchController.text;
      _everythingFuture = _newsApiService.fetchEverything(query: _currentQuery);
    });
  }

  Future<void> _onRefresh() async {
    setState(() {
      _headlineFuture = _newsApiService.fetchTopHeadlines();
      _everythingFuture = _newsApiService.fetchEverything(query: _currentQuery);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _onSearch(),
        decoration: InputDecoration(
          hintText: 'Search news (e.g. cricket, politics, tech...)',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.send),
            onPressed: _onSearch,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 0,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today\'s News'), centerTitle: true),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          children: [
            _buildSearchBar(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: const [
                  Text(
                    'Top Headlines',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 230,
              child: FutureBuilder<List<Articles>>(
                future: _headlineFuture,
                builder: (_, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Headline Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (snapshot.hasData) {
                    final list = snapshot.data!;
                    if (list.isEmpty) {
                      return const Center(child: Text('No headlines found.'));
                    }
                    return HeadlineSlider(articles: list);
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),

            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: const [
                  Text(
                    'All News',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            FutureBuilder<List<Articles>>(
              future: _everythingFuture,
              builder: (_, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 32.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'News Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (snapshot.hasData) {
                  final list = snapshot.data!;
                  if (list.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(
                        child: Text('No news found for this query.'),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      return ArticleListItem(article: list[index]);
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
