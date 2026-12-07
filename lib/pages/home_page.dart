import 'package:flutter/material.dart';
import '../services/home_service.dart';
import '../models/article_model.dart';
import '../services/article_service.dart';
import 'article_detail_page.dart';
import 'education_article_page.dart';
import '../widgets/recent_history_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _homeService = HomeService();
  late Future<HomeSummary> _summaryFuture;

  final _articleService = ArticleService();
  late Future<List<ArticleModel>> _topArticlesFuture;

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _darkGreen = Color(0xFF2D531A);
  static const _bgLight = Color(0xFFF7F8F7);
  static const _textDark = Color(0xFF141814);

  @override
  void initState() {
    super.initState();
    _summaryFuture = _homeService.fetchHomeSummary();
    _topArticlesFuture = _loadTopArticles();
  }

  Future<List<ArticleModel>> _loadTopArticles() async {
    final allArticles = await _articleService.fetchArticles();
    return allArticles.take(3).toList();
  }

  Future<void> _refreshSummary() async {
    setState(() {
      _summaryFuture = _homeService.fetchHomeSummary();
      _topArticlesFuture = _loadTopArticles();
    });
    await Future.wait([_summaryFuture, _topArticlesFuture]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: FutureBuilder<HomeSummary>(
        future: _summaryFuture,
        builder: (context, snapshot) {
          final nama = snapshot.data?.nama ?? 'Memuat...';
          final coins = snapshot.data?.coinsAmount ?? 0;

          return RefreshIndicator(
            color: _primaryGreen,
            onRefresh: _refreshSummary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, nama, coins),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: RecentHistorySection(),
                  ),
                  const SizedBox(height: 24),
                  _buildEducationSection(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String nama, int coins) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 16,
        20,
        24,
      ),
      decoration: const BoxDecoration(
        color: _primaryGreen,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $nama',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Yuk, kelola sampah organikmu hari ini!',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  // TODO: Buka halaman notifikasi
                },
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Orgle Coins',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Image.asset(
                'assets/images/orgle_coin.png',
                width: 38,
                height: 38,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Text(
                '$coins',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                // TODO: Navigasi ke halaman Redeem Reward
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _darkGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.card_giftcard_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Redeem Reward',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Education Article',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EducationArticlePage()),
                  );
                },
                child: const Row(
                  children: [
                    Text(
                      'See all',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _darkGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<ArticleModel>>(
            future: _topArticlesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 215,
                  child: Center(
                    child: CircularProgressIndicator(color: _primaryGreen),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE1E6DF)),
                  ),
                  child: const Text(
                    'Gagal memuat artikel edukasi.',
                    style: TextStyle(color: Colors.redAccent, fontSize: 13),
                  ),
                );
              }

              final articles = (snapshot.data ?? []).take(3).toList();
              if (articles.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE1E6DF)),
                  ),
                  child: const Text(
                    'Belum ada artikel tersedia.',
                    style: TextStyle(color: Color(0xFF6B726B), fontSize: 13),
                  ),
                );
              }

              return SizedBox(
                height: 215,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    return _homeArticleCard(articles[index]);
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _homeArticleCard(ArticleModel article) {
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
        width: 245,
        margin: const EdgeInsets.only(right: 14),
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
              height: 118,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 118,
                color: const Color(0xFFEAF0E8),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: _primaryGreen,
                  size: 30,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      article.timeAgo,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF6B726B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}