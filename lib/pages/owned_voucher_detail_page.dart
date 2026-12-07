import 'package:flutter/material.dart';
import '../models/user_voucher_model.dart';

class OwnedVoucherDetailPage extends StatelessWidget {
  final UserVoucherModel item;

  const OwnedVoucherDetailPage({super.key, required this.item});

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _ctaGreen = Color(0xFF2B7A2B);
  static const _disabledGrey = Color(0xFFB0B6B0);
  static const _borderGreen = Color(0xFF9AC96B);
  static const _bgLight = Color(0xFFF8F9F7);
  static const _textDark = Color(0xFF141814);
  static const _textMuted = Color(0xFF5E665E);

  static const _monthsFull = [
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
    final month = _monthsFull[(date.month - 1).clamp(0, 11)];
    return '$day $month ${date.year}';
  }

  void _showQrModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.voucher.nameVoucher,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'By ${item.voucher.partnerName}',
                style: const TextStyle(fontSize: 13.5, color: _textMuted),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F7F0),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _borderGreen),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.qr_code_2_rounded,
                      size: 108,
                      color: _textDark,
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      item.voucherCode,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        color: _textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'This QR only can be redeemed at certain locations.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: _textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final voucher = item.voucher;
    final usable = item.isUsable;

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
                          : 'Tukarkan voucher ini di lokasi mitra yang tersedia.',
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
                      Expanded(
                        child: Text(
                          'This QR only can be redeemed at certain locations.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF5E665E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: usable ? () => _showQrModal(context) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _ctaGreen,
                        disabledBackgroundColor: _disabledGrey,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        usable ? 'Show QR Code' : item.actionLabel,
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