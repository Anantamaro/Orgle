import 'package:flutter/material.dart';
import '../models/voucher_model.dart';
import '../services/voucher_service.dart';

class VoucherDetailPage extends StatefulWidget {
  final VoucherModel voucher;
  final int userCoins;
  final Future<void> Function(VoucherModel voucher)? onExchange;

  const VoucherDetailPage({
    super.key,
    required this.voucher,
    required this.userCoins,
    this.onExchange,
  });

  @override
  State<VoucherDetailPage> createState() => _VoucherDetailPageState();
}

class _VoucherDetailPageState extends State<VoucherDetailPage> {
  final _service = VoucherService();
  bool _isSubmitting = false;

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _ctaGreen = Color(0xFF569422);
  static const _borderGreen = Color(0xFF9AC96B);
  static const _bgLight = Color(0xFFF8F9F7);
  static const _textDark = Color(0xFF141814);
  static const _textMuted = Color(0xFF5E665E);

  static const _monthsFullId = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _formatExpiredLong(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _monthsFullId[(date.month - 1).clamp(0, 11)];
    return '$day $month ${date.year}';
  }

  Future<void> _handleExchange() async {
  if (_isSubmitting) return;

  setState(() => _isSubmitting = true);
  try {
    if (widget.onExchange != null) {
      await widget.onExchange!(widget.voucher);
      if (!mounted) return;
      Navigator.pop(context, true);
      return;
    }

    await _service.redeemVoucher(widget.voucher.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voucher berhasil dibeli'),
        backgroundColor: _ctaGreen,
        duration: Duration(seconds: 2),
      ),
    );
    Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('PostgrestException: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menukar voucher: $message'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final voucher = widget.voucher;
    final canExchange =
        voucher.isAvailable && widget.userCoins >= voucher.price && !_isSubmitting;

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
                    onPressed:
                        _isSubmitting ? null : () => Navigator.pop(context, false),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: _textDark,
                      size: 24,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Detail Voucher',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: 190,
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
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F7F0),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _borderGreen, width: 1.1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            voucher.nameVoucher,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'By ${voucher.partnerName}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Stock Available',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: _textDark,
                                ),
                              ),
                              Text(
                                '${voucher.quota}',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: _textDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Expires Until: ${_formatExpiredLong(voucher.expired)}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: _textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      (voucher.description != null &&
                              voucher.description!.trim().isNotEmpty)
                          ? voucher.description!.trim()
                          : 'Tukarkan koin Anda untuk mendapatkan voucher ini.',
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.45,
                        color: Color(0xFF3A443A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: Color(0xFF5E665E),
                      ),
                      SizedBox(width: 6),
                      Text(
                        "The purchase can't be undone.",
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF5E665E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: canExchange ? _handleExchange : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _ctaGreen,
                        disabledBackgroundColor: const Color(0xFFB5BEB5),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white70,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Exchange ${voucher.price} Coins',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackBanner() {
    return Container(
      color: const Color(0xFF283324),
      alignment: Alignment.center,
      child: const Icon(
        Icons.eco_outlined,
        size: 52,
        color: Color(0xFF9AC96B),
      ),
    );
  }
}