enum TransactionType { deposit, voucher }

class TransactionItemModel {
  final String id;
  final String? transactionId; // Diisi untuk deposit agar bisa dibuka ke TransactionDetailPage
  final TransactionType type;
  final String title;
  final DateTime createdAt;
  final int coinsAmount;
  final String status;

  const TransactionItemModel({
    required this.id,
    this.transactionId,
    required this.type,
    required this.title,
    required this.createdAt,
    required this.coinsAmount,
    this.status = 'pending',
  });

  bool get isDeposit => type == TransactionType.deposit;
}