import 'package:flutter/material.dart';
import '../models/transaction_item_model.dart';
import '../services/transaction_history_service.dart';
import '../pages/transaction_detail_page.dart';
import '../pages/transaction_list_page.dart';

class RecentHistorySection extends StatefulWidget {
  final Future<void> Function()? onSeeAll;

  const RecentHistorySection({super.key, this.onSeeAll});

  @override
  State<RecentHistorySection> createState() => _RecentHistorySectionState();
}

class _RecentHistorySectionState extends State<RecentHistorySection> {
  final _service = TransactionHistoryService();
  late Future<List<TransactionItemModel>> _recentFuture;

  static const _accentGreen = Color(0xFF67A81E);
  static const _textDark = Color(0xFF141814);
  static const _coinAssetPath = 'assets/images/orgle_coin.png';

  static const List<String> _monthNames = [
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

  @override
  void initState() {
    super.initState();
    _recentFuture = _service.fetchRecentTransactions(limit: 3);
  }

  void refresh() {
    setState(() {
      _recentFuture = _service.fetchRecentTransactions(limit: 3);
    });
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = _monthNames[(dt.month - 1).clamp(0, 11)];
    return '$day $month ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent History',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            TextButton(
              onPressed: () async {
                if (widget.onSeeAll != null) {
                  await widget.onSeeAll!();
                } else {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TransactionListPage(showBackButton: true),
                    ),
                  );
                }
                refresh();
              },
              child: const Text(
                'See All',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _accentGreen,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FutureBuilder<List<TransactionItemModel>>(
          future: _recentFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: CircularProgressIndicator(color: _accentGreen),
                ),
              );
            }

            if (snapshot.hasError) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Gagal memuat riwayat: ${snapshot.error}',
                  style: const TextStyle(fontSize: 13, color: Colors.redAccent),
                ),
              );
            }

            final items = snapshot.data ?? [];
            if (items.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEDEDED),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        size: 32,
                        color: Color(0xFF94A18E),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No transaction yet',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Your recent deposit or voucher activity will show up here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B726B),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: items.map((item) {
                final isDeposit = item.isDeposit;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: isDeposit && item.transactionId != null
                          ? () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TransactionDetailPage(
                                    transactionId: item.transactionId!,
                                  ),
                                ),
                              );
                              refresh();
                            }
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE3E4E3),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: isDeposit
                                    ? Image.asset(
                                        _coinAssetPath,
                                        width: 30,
                                        height: 30,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => const Icon(
                                          Icons.monetization_on_rounded,
                                          color: _accentGreen,
                                          size: 26,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.confirmation_number_outlined,
                                        color: Color(0xFF4E8D1B),
                                        size: 22,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: _textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatDate(item.createdAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF4A4E4A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isDeposit ? '+ ${item.coinsAmount}' : '- ${item.coinsAmount}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: item.coinsAmount == 0
                                    ? const Color(0xFF8E918E)
                                    : (isDeposit ? _accentGreen : const Color(0xFF8E918E)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}