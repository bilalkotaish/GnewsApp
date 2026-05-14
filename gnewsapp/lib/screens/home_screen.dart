import 'package:flutter/material.dart';
import '../models/articles.dart';
import '../service/news_service.dart';
import '../utils/constant.dart';
import '../widgets/news_card.dart';
import 'article_details.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<NewsArticle> _articles = [];
  List<NewsArticle> _filteredArticles = [];
  bool _isLoading = false;
  int _maxArticles = 10;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  Future<void> _fetchNews() async {
    setState(() => _isLoading = true);
    try {
      if (_searchQuery.isEmpty) {
        _articles = await _apiService.fetchTopHeadlines(max: _maxArticles);
      } else {
        _articles = await _apiService.searchNews(
          _searchQuery,
          max: _maxArticles,
        );
      }
      _filteredArticles = _articles;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _filterArticles(String query) {
    setState(() {
      _filteredArticles = _articles.where((article) {
        final titleMatch = article.title.toLowerCase().contains(
          query.toLowerCase(),
        );
        final sourceMatch = article.source.name.toLowerCase().contains(
          query.toLowerCase(),
        );
        // Note: GNews API usually includes source name, we use it as 'author' or source filter
        return titleMatch || sourceMatch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            _buildSearchAndFilters(),
            _buildArticleList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good Morning,',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              'Discover Trends',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: AppStrings.searchPlaceholder,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onChanged: (val) {
                  // We can either filter local list or wait for submit to search API
                  _filterArticles(val);
                },
                onSubmitted: (val) {
                  setState(() => _searchQuery = val);
                  _fetchNews();
                },
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Text(
                  'Showing:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 10),
                DropdownButton<int>(
                  value: _maxArticles,
                  items: [10, 20, 50].map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text('$value articles'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _maxArticles = val);
                      _fetchNews();
                    }
                  },
                ),
                const Spacer(),
                if (_searchQuery.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                        _maxArticles = 10;
                      });
                      _fetchNews();
                    },
                    child: const Text(
                      'Clear Search',
                      style: TextStyle(color: AppColors.accent),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleList() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

    if (_filteredArticles.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: Text(AppStrings.noResults)),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final article = _filteredArticles[index];
          return NewsCard(
            article: article,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ArticleDetailScreen(article: article),
              ),
            ),
          );
        }, childCount: _filteredArticles.length),
      ),
    );
  }
}
