import 'package:flutter/material.dart';
import 'package:proyek/pages/deposit_page.dart';
import '../models/shop_model.dart';
import '../services/shop_service.dart';

class FindPage extends StatefulWidget {
  const FindPage({super.key});

  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  final _shopService = ShopService();
  final _searchController = TextEditingController();

  List<ShopModel> _shops = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _buttonGreen = Color(0xFF1F6B2B);
  static const _borderGreen = Color(0xFF9AC96B);
  static const _bgLight = Color(0xFFF9FAF8);
  static const _textDark = Color(0xFF141814);

  @override
  void initState() {
    super.initState();
    _loadShops();
  }

  Future<void> _loadShops({String query = ''}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _shopService.fetchShops(query: query);
      if (!mounted) return;
      setState(() {
        _shops = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat drop point: $e';
        _isLoading = false;
      });
    }
  }

  void _onDepositTap(ShopModel shop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DepositPage(shop: shop),
      ),
    );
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
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Material(
                elevation: 2,
                shadowColor: Colors.black12,
                borderRadius: BorderRadius.circular(14),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => _loadShops(query: value),
                  decoration: InputDecoration(
                    hintText: 'Search Drop Point....',
                    hintStyle: const TextStyle(
                      color: Color(0xFF9EA59E),
                      fontSize: 15,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF9EA59E),
                      size: 24,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _primaryGreen, width: 1.4),
                    ),
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 6, 20, 12),
              child: Text(
                'Recommendations',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
            ),
            Expanded(child: _buildListBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildListBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _primaryGreen),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      );
    }

    if (_shops.isEmpty) {
      return const Center(
        child: Text(
          'Drop point belum tersedia.',
          style: TextStyle(color: Color(0xFF6B726B), fontSize: 14),
        ),
      );
    }

    return RefreshIndicator(
      color: _primaryGreen,
      onRefresh: () => _loadShops(query: _searchController.text),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 2, 20, 96),
        itemCount: _shops.length,
        itemBuilder: (context, index) => _buildShopCard(_shops[index]),
      ),
    );
  }

  Widget _buildShopCard(ShopModel shop) {
    final addressText = (shop.address != null && shop.address!.trim().isNotEmpty)
        ? shop.address!.trim()
        : (shop.linkAddress ?? 'Lokasi drop point');
    final isOpenNow = shop.isCurrentlyOpen;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderGreen, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            shop.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _primaryGreen,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            addressText,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF232823),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                isOpenNow ? 'Open' : 'Close',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isOpenNow ? _primaryGreen : const Color(0xFF9EA59E),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '•',
                  style: TextStyle(color: Color(0xFF9EA59E), fontSize: 14),
                ),
              ),
              Text(
                'Closes at ${shop.close}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF232823),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 0.8, color: Color(0xFFDDE3DA)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    '${shop.price}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Image.asset(
                    'assets/images/orgle_coin.png',
                    width: 22,
                    height: 22,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.monetization_on,
                      size: 22,
                      color: _primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    '/ kg',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: isOpenNow ? () => _onDepositTap(shop) : null,
                icon: const Icon(Icons.account_balance_outlined, size: 18),
                label: const Text(
                  'Deposit',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.disabled)) {
                      return const Color(0xFFD6DBD4);
                    }
                    return _buttonGreen;
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.disabled)) {
                      return const Color(0xFF7D857D);
                    }
                    return Colors.white;
                  }),
                  elevation: const WidgetStatePropertyAll(0),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}