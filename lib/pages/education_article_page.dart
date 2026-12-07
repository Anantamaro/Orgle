import 'package:flutter/material.dart';
import '../models/article_model.dart';
import '../services/article_service.dart';
import 'article_detail_page.dart';

class EducationArticlePage extends StatefulWidget {
  const EducationArticlePage({super.key});

  @override
  State<EducationArticlePage> createState() => _EducationArticlePageState();
}

class _EducationArticlePageState extends State<EducationArticlePage> {
  final _articleService = ArticleService();
  final _searchController = TextEditingController();

  List<ArticleModel> _articles = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _bgLight = Color(0xFFF7F8F7);
  static const _textDark = Color(0xFF141814);

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  Future<void> _loadArticles({String query = ''}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _articleService.fetchArticles(query: query);
      if (!mounted) return;
      setState(() {
        _articles = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat artikel: $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: _textDark),
                  ),
                  const Expanded(
                    child: Text(
                      'Education & Article',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _primaryGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => _loadArticles(query: value),
                decoration: InputDecoration(
                  hintText: 'Search Article...',
                  hintStyle: const TextStyle(color: Color(0xFF8B938B), fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF8B938B)),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, color: Color(0xFF8B938B)),
                          onPressed: () {
                            _searchController.clear();
                            _loadArticles(query: '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFD5DDD2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _primaryGreen),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _loadArticles(query: _searchController.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_articles.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada artikel ditemukan.',
          style: TextStyle(color: Color(0xFF6B726B), fontSize: 14),
        ),
      );
    }

    return RefreshIndicator(
      color: _primaryGreen,
      onRefresh: () => _loadArticles(query: _searchController.text),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: _articles.length,
        itemBuilder: (context, index) {
          final article = _articles[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ArticleDetailPage(article: article),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE1E6DF)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.network(
                    article.imageUrl,
                    width: double.infinity,
                    height: 185,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 185,
                      color: const Color(0xFFEAF0E8),
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image_outlined, size: 36, color: _primaryGreen),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: _textDark,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          article.timeAgo,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF6B726B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}