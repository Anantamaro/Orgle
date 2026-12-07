import 'package:flutter/material.dart';
import '../models/voucher_model.dart';
import '../services/voucher_service.dart';
import 'voucher_detail_page.dart';
import 'your_reward_page.dart';

class RewardsPage extends StatefulWidget {
  final VoidCallback? onOpenYourReward;
  final Future<void> Function(VoucherModel voucher, int Coins)?
      onRedeemVoucher;

  const RewardsPage({
    super.key,
    this.onOpenYourReward,
    this.onRedeemVoucher,
  });

  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  final _service = VoucherService();
  late Future<_RewardsBundle> _bundleFuture;

  static const _coinAssetPath = 'assets/images/orgle_coin.png';
  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _buttonGreen = Color(0xFF569422);
  static const _coinCardBg = Color(0xFFEAF6E3);
  static const _borderGreen = Color(0xFF9AC96B);
  static const _bgLight = Color(0xFFF8F9F7);
  static const _textDark = Color(0xFF141814);
  static const _textMuted = Color(0xFF5E665E);

  static const _monthsShortId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  @override
  void initState() {
    super.initState();
    _bundleFuture = _loadBundle();
  }

  Future<_RewardsBundle> _loadBundle() async {
    final results = await Future.wait([
      _service.fetchUserCoins(),
      _service.fetchAvailableVouchers(),
    ]);
    return _RewardsBundle(
      coins: results[0] as int,
      vouchers: results[1] as List<VoucherModel>,
    );
  }

  String _formatExpired(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _monthsShortId[(date.month - 1).clamp(0, 11)];
    return '$day $month ${date.year}';
  }

  Widget _buildCoinImage({
    required double size,
    Color fallbackBg = const Color(0xFF8EC94B),
    Color fallbackIconColor = Colors.white,
  }) {
    return Image.asset(
      _coinAssetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: fallbackBg,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.eco_rounded,
          size: size * 0.62,
          color: fallbackIconColor,
        ),
      ),
    );
  }

  Future<void> _openDetailVoucher(VoucherModel voucher, int userCoins) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => VoucherDetailPage(
          voucher: voucher,
          userCoins: userCoins,
          onExchange: widget.onRedeemVoucher != null
              ? (v) async {
                  await widget.onRedeemVoucher!(v, userCoins);
                  if (context.mounted) Navigator.pop(context, true);
                }
              : null,
        ),
      ),
    );

    if (result == true && mounted) {
      setState(() => _bundleFuture = _loadBundle());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<_RewardsBundle>(
          future: _bundleFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _primaryGreen),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Gagal memuat rewards: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() => _bundleFuture = _loadBundle());
                        },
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

            final bundle = snapshot.data!;

            return RefreshIndicator(
              color: _primaryGreen,
              onRefresh: () async {
                setState(() => _bundleFuture = _loadBundle());
                await _bundleFuture;
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                children: [
                  _buildCoinsHeader(bundle.coins),
                  const SizedBox(height: 22),
                  const Text(
                    'Available Voucher',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (bundle.vouchers.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'Belum ada voucher tersedia saat ini.',
                          style: TextStyle(color: _textMuted),
                        ),
                      ),
                    )
                  else
                    ...bundle.vouchers.map(
                      (voucher) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildVoucherCard(voucher, bundle.coins),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCoinsHeader(int coins) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: _coinCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderGreen.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Orgle Coins',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    coins.toString(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _primaryGreen,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildCoinImage(size: 24),
                ],
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () async {
              if (widget.onOpenYourReward != null) {
                widget.onOpenYourReward!();
                return;
              }
              final didRedeem = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const YourRewardPage()),
              );
              if (didRedeem == true && mounted) {
                setState(() => _bundleFuture = _loadBundle());
              }
            },
            icon: const Icon(Icons.card_giftcard_rounded, size: 18),
            label: const Text(
              'Your Reward',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _buttonGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoucherCard(VoucherModel voucher, int userCoins) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: SizedBox(
              height: 170,
              width: double.infinity,
              child: (voucher.imageUrl != null &&
                      voucher.imageUrl!.trim().isNotEmpty)
                  ? Image.network(
                      voucher.imageUrl!.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _fallbackBanner(),
                    )
                  : _fallbackBanner(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  voucher.nameVoucher,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'By ${voucher.partnerName}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: _textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: _textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Berlaku s.d. ${_formatExpired(voucher.expired)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: _textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: voucher.isAvailable
                        ? () => _openDetailVoucher(voucher, userCoins)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2B7A2B),
                      disabledBackgroundColor: const Color(0xFFB5BEB5),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white70,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Exchange ${voucher.price}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 5),
                        _buildCoinImage(
                          size: 18,
                          fallbackBg: Colors.white24,
                        ),
                        const SizedBox(width: 5),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackBanner() {
    return Container(
      color: const Color(0xFF283324),
      alignment: Alignment.center,
      child: const Icon(
        Icons.eco_outlined,
        size: 48,
        color: Color(0xFF9AC96B),
      ),
    );
  }
}

class _RewardsBundle {
  final int coins;
  final List<VoucherModel> vouchers;

  const _RewardsBundle({required this.coins, required this.vouchers});
}