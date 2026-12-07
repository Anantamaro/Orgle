import 'package:flutter/material.dart';
import '../models/transaction_item_model.dart';
import '../services/transaction_history_service.dart';
import 'transaction_detail_page.dart';

class TransactionListPage extends StatefulWidget {
  final bool showBackButton;

  const TransactionListPage({super.key, this.showBackButton = true});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  final _service = TransactionHistoryService();

  static const int _minYear = 2026;
  late final int _maxYear;
  late int _selectedYear;
  late Future<List<TransactionItemModel>> _transactionsFuture;

  static const _headerGreen = Color(0xFF5B9E17);
  static const _accentGreen = Color(0xFF67A81E);
  static const _borderGreen = Color(0xFF3A6B19);
  static const _bgGray = Color(0xFFEDEDED);
  static const _textDark = Color(0xFF141814);

  // Sesuaikan path asset gambar koin milikmu di pubspec.yaml
  static const String _coinAssetPath = 'assets/images/orgle_coin.png';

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
    final currentYear = DateTime.now().year;
    _maxYear = currentYear < _minYear ? _minYear : currentYear;
    _selectedYear = _maxYear;
    _loadData();
  }

  void _loadData() {
    _transactionsFuture = _service.fetchTransactionsByYear(_selectedYear);
  }

  bool get _canGoPrev => _selectedYear > _minYear;
  bool get _canGoNext => _selectedYear < _maxYear;

  void _changeYear(int delta) {
    final target = _selectedYear + delta;
    if (target < _minYear || target > _maxYear) return;
    setState(() {
      _selectedYear = target;
      _loadData();
    });
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = _monthNames[(dt.month - 1).clamp(0, 11)];
    return '$day $month ${dt.year}';
  }

  Map<int, List<TransactionItemModel>> _groupByMonth(
      List<TransactionItemModel> items) {
    final Map<int, List<TransactionItemModel>> grouped = {};
    for (final item in items) {
      grouped.putIfAbsent(item.createdAt.month, () => []).add(item);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGray,
      body: Column(
        children: [
          // Header Hijau
          Container(
            color: _headerGreen,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              bottom: 14,
              left: 8,
              right: 8,
            ),
            child: Row(
              children: [
                if (widget.showBackButton)
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: _textDark),
                  )
                else
                  const SizedBox(width: 48),
                const Expanded(
                  child: Text(
                    'Transaction',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          // Year Selector (dibatasi 2026 s.d. tahun saat ini, mendukung klik & swipe)
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 10),
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity > 150) {
                  _changeYear(-1);
                } else if (velocity < -150) {
                  _changeYear(1);
                }
              },
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: _bgGray,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _borderGreen, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: _canGoPrev ? () => _changeYear(-1) : null,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(9),
                      ),
                      child: SizedBox(
                        width: 40,
                        height: 44,
                        child: Icon(
                          Icons.chevron_left_rounded,
                          size: 28,
                          color: _canGoPrev ? _accentGreen : Colors.grey.shade400,
                        ),
                      ),
                    ),
                    Container(width: 1, height: 44, color: _borderGreen),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Text(
                        '$_selectedYear',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _accentGreen,
                        ),
                      ),
                    ),
                    Container(width: 1, height: 44, color: _borderGreen),
                    InkWell(
                      onTap: _canGoNext ? () => _changeYear(1) : null,
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(9),
                      ),
                      child: SizedBox(
                        width: 40,
                        height: 44,
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 28,
                          color: _canGoNext ? _accentGreen : Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Daftar Transaksi / Empty State
          Expanded(
            child: FutureBuilder<List<TransactionItemModel>>(
              future: _transactionsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _headerGreen),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Gagal memuat transaksi: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  );
                }

                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return _buildEmptyState();
                }

                final grouped = _groupByMonth(items);
                final sortedMonths = grouped.keys.toList()
                  ..sort((a, b) => b.compareTo(a));

                return RefreshIndicator(
                  color: _headerGreen,
                  onRefresh: () async {
                    setState(_loadData);
                    await _transactionsFuture;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    itemCount: sortedMonths.length,
                    itemBuilder: (context, index) {
                      final month = sortedMonths[index];
                      final monthItems = grouped[month]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 10),
                            child: Text(
                              _monthNames[(month - 1).clamp(0, 11)],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: _textDark,
                              ),
                            ),
                          ),
                          ...monthItems.map(_buildTransactionCard),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 42,
                color: Color(0xFF94A18E),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No transaction yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Your deposit and voucher transactions in $_selectedYear will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B726B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(TransactionItemModel item) {
    final isDeposit = item.isDeposit;
    final signedDelta = isDeposit ? item.coinsAmount.abs() : -item.coinsAmount.abs();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isDeposit && item.transactionId != null
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TransactionDetailPage(
                        transactionId: item.transactionId!,
                      ),
                    ),
                  );
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                // Lingkaran Icon Koin (Deposit) atau Voucher (Redeem)
                Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE3E4E3),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isDeposit
                        ? Image.asset(
                            _coinAssetPath,
                            width: 32,
                            height: 32,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.monetization_on_rounded,
                              color: _accentGreen,
                              size: 28,
                            ),
                          )
                        : const Icon(
                            Icons.confirmation_number_outlined,
                            color: Color(0xFF4E8D1B),
                            size: 24,
                          ),
                  ),
                ),
                const SizedBox(width: 12),

                // Judul & Tanggal
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatDate(item.createdAt),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF4A4E4A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                _buildCoinDeltaText(signedDelta),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoinDeltaText(int delta) {
    final isExpense = delta < 0;
    final absVal = delta.abs();
    final label = isExpense ? '- $absVal' : '+ $absVal';

    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: isExpense
            ? const Color(0xFFD32F2F)
            : (delta > 0 ? _accentGreen : const Color(0xFF8E918E)),
      ),
    );
  }
}