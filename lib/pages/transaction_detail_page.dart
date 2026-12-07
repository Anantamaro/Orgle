import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/transaction_detail_model.dart';
import '../services/transaction_service.dart';

class TransactionDetailPage extends StatefulWidget {
  final String transactionId;

  const TransactionDetailPage({super.key, required this.transactionId});

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  final _service = TransactionService();
  late Future<TransactionDetailModel> _detailFuture;

  static const _primaryGreen = Color(0xFF4E8D1B);
  static const _darkGreen = Color(0xFF2D531A);
  static const _ctaGreen = Color(0xFF639E1E);
  static const _borderGreen = Color(0xFF9AC96B);
  static const _bannerYellow = Color(0xFFF3E47A);
  static const _bannerVerified = Color(0xFFDFF2D8);
  static const _bannerCancelled = Color(0xFFFDE2E1);
  static const _bgLight = Color(0xFFF8F9F7);
  static const _textDark = Color(0xFF141814);

  static const _monthsId = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _detailFuture = _service.fetchByTransactionId(widget.transactionId);
  }

  String _formatNumber(double val) {
    if (val == val.roundToDouble()) return val.toInt().toString();
    return val
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'\.?0+$'), '')
        .replaceAll('.', ',');
  }

  String _formatDeadline(DateTime createdAt, String closeStr) {
    final cleaned = closeStr.trim().replaceAll(':', '.');
    final parts = cleaned.split('.');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 17) : 17;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    final day = createdAt.day.toString().padLeft(2, '0');
    final monthName = _monthsId[(createdAt.month - 1).clamp(0, 11)];
    final year = createdAt.year;
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');

    return '$day $monthName $year\n$hh:$mm:00 WIB';
  }

  Future<void> _openRoute(String? linkAddress) async {
    if (linkAddress == null || linkAddress.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link rute drop point belum tersedia.')),
      );
      return;
    }

    final uri = Uri.tryParse(linkAddress.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka rute.')),
      );
    }
  }

  void _copyPickupCode(String code) {
    if (code.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: code.trim()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kode $code disalin')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: FutureBuilder<TransactionDetailModel>(
          future: _detailFuture,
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
                        'Gagal memuat detail transaksi: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _detailFuture = _service.fetchByTransactionId(
                              widget.transactionId,
                            );
                          });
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

            final data = snapshot.data!;
            final statusKey = data.effectiveStatus;
            final isVerified = statusKey == 'verified';
            final isCancelled = statusKey == 'cancelled';

            final bannerColor = isCancelled
                ? _bannerCancelled
                : (isVerified ? _bannerVerified : _bannerYellow);
            final bannerTextColor =
                isCancelled ? const Color(0xFFB42318) : _textDark;

            return Column(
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
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Detail Transaction',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _primaryGreen,
                            fontSize: 19,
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
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 9,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: bannerColor,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14),
                            ),
                          ),
                          child: Text(
                            data.statusLabel,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: bannerTextColor,
                            ),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(16),
                            ),
                            border: Border.all(color: _borderGreen, width: 1.1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          data.shopName,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: _textDark,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          data.shopAddress,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            color: Color(0xFF3A443A),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton.icon(
                                    onPressed: () =>
                                        _openRoute(data.shopLinkAddress),
                                    icon: const Icon(
                                      Icons.location_on_outlined,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'RUTE',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _primaryGreen,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Transaction ID',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Color(0xFF3A443A),
                                    ),
                                  ),
                                  Text(
                                    data.transactionId,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: _textDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Please complete your deposit by:',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Color(0xFF3A443A),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatDeadline(
                                      data.createdAt,
                                      data.shopClose,
                                    ),
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: _textDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const Divider(
                                height: 1,
                                color: Color(0xFFD5DDD2),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Note:',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: _textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                (data.note != null &&
                                        data.note!.trim().isNotEmpty)
                                    ? data.note!.trim()
                                    : '-',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: Color(0xFF3A443A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        _valueCard(
                          title: 'Estimation Value',
                          subtitle:
                              'This is an estimated value, not the final value.',
                          weightLabel: 'Estimated Waste Weight',
                          earnedLabel: 'Estimation Earned',
                          priceText: '${data.pricePerKg} Coins / kg',
                          weightText: '${_formatNumber(data.estimateWeight)} kg',
                          earnedText: '${data.estimateEarned} Coins',
                          earnedColor: const Color(0xFF9EA59E),
                        ),
                        const SizedBox(height: 14),
                        _valueCard(
                          title: 'Actual Value',
                          subtitle: 'This value is final after weighing the waste.',
                          weightLabel: 'Actual Waste Weight',
                          earnedLabel: 'Actual Earned',
                          priceText: '${data.pricePerKg} Coins / kg',
                          weightText: data.effectiveActualWeight != null
                              ? '${_formatNumber(data.effectiveActualWeight!)} kg'
                              : '-',
                          earnedText: data.effectiveActualEarned != null
                              ? '${data.effectiveActualEarned} Coins'
                              : '-',
                          earnedColor: isCancelled
                              ? const Color(0xFFB42318)
                              : (isVerified ? _primaryGreen : const Color(0xFF9EA59E)),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 15,
                            color: Color(0xFF8C948C),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Give this code to the officer at drop point.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF8C948C),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => _copyPickupCode(data.pickupCode),
                        child: Container(
                          width: double.infinity,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isCancelled
                                ? const Color(0xFF9EA59E)
                                : _ctaGreen,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            data.pickupCode.split('').join(' '),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _valueCard({
    required String title,
    required String subtitle,
    required String weightLabel,
    required String earnedLabel,
    required String priceText,
    required String weightText,
    required String earnedText,
    required Color earnedColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderGreen, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _darkGreen,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B726B)),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Price per kg',
                style: TextStyle(fontSize: 14, color: _textDark),
              ),
              Text(
                priceText,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                weightLabel,
                style: const TextStyle(fontSize: 14, color: _textDark),
              ),
              Text(
                weightText,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                earnedLabel,
                style: const TextStyle(fontSize: 14, color: _textDark),
              ),
              Text(
                earnedText,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: earnedColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}