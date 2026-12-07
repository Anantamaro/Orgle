import 'package:flutter/material.dart';
import '../models/user_voucher_model.dart';
import '../services/voucher_service.dart';
import 'owned_voucher_detail_page.dart';

class YourRewardPage extends StatefulWidget {
  final void Function(UserVoucherModel item)? onCheckQrCode;

  const YourRewardPage({super.key, this.onCheckQrCode});

  @override
  State<YourRewardPage> createState() => _YourRewardPageState();
}

class _YourRewardPageState extends State<YourRewardPage> {
  final _service = VoucherService();
  late Future<List<UserVoucherModel>> _vouchersFuture;

  static const _primaryGreen = Color(0xFF4E8D1B);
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
    _reloadVouchers();
  }

  void _reloadVouchers() {
    _vouchersFuture = _service.fetchUserVouchers();
  }

  String _formatExpired(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _monthsShortId[(date.month - 1).clamp(0, 11)];
    return '$day $month ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: _textDark,
                      size: 24,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Your Reward',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textDark,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<UserVoucherModel>>(
                future: _vouchersFuture,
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
                        child: Text(
                          'Gagal memuat reward Anda: ${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    );
                  }

                  final items = snapshot.data ?? [];
                  if (items.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.confirmation_number_outlined,
                              size: 52,
                              color: Color(0xFF9EA59E),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Belum ada voucher yang ditukar',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: _textDark,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Tukarkan Orgle Coins kamu dengan voucher menarik di halaman Rewards.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: _textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final availableItems =
                      items.where((e) => e.isUsable).toList();
                  final inactiveItems =
                      items.where((e) => !e.isUsable).toList();

                  return RefreshIndicator(
                    color: _primaryGreen,
                    onRefresh: () async {
                      setState(() {
                        _vouchersFuture = _service.fetchUserVouchers();
                      });
                      await _vouchersFuture;
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                      children: [
                        if (availableItems.isNotEmpty) ...[
                          const Text(
                            'Available Voucher',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ...availableItems.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildUserVoucherCard(context, item),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        if (inactiveItems.isNotEmpty) ...[
                          const Text(
                            'Expired Voucher',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ...inactiveItems.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildUserVoucherCard(context, item),
                            ),
                          ),
                        ],
                      ],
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

  Widget _buildUserVoucherCard(BuildContext context, UserVoucherModel item) {
    final voucher = item.voucher;
    final usable = item.isUsable;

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
                    onPressed: usable
                        ? () {
                            if (widget.onCheckQrCode != null) {
                              widget.onCheckQrCode!(item);
                              return;
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OwnedVoucherDetailPage(item: item),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2B7A2B),
                      disabledBackgroundColor: const Color(0xFFB0B6B0),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      item.actionLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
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