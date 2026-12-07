class TransactionDetailModel {
  final String depositId;
  final String transactionId;
  final String pickupCode;
  final String status;
  final DateTime createdAt;
  final String? note;

  final String shopName;
  final String shopAddress;
  final String? shopLinkAddress;
  final String shopClose;
  final int pricePerKg;

  final double estimateWeight;
  final int estimateEarned;

  final double? actualWeight;
  final int? actualEarned;
  final String? officerNote;

  const TransactionDetailModel({
    required this.depositId,
    required this.transactionId,
    required this.pickupCode,
    required this.status,
    required this.createdAt,
    this.note,
    required this.shopName,
    required this.shopAddress,
    this.shopLinkAddress,
    required this.shopClose,
    required this.pricePerKg,
    required this.estimateWeight,
    required this.estimateEarned,
    this.actualWeight,
    this.actualEarned,
    this.officerNote,
  });

  bool get isVerified =>
      status.toLowerCase() == 'verified' || actualWeight != null || actualEarned != null;

  DateTime get deadline {
    final cleaned = shopClose.trim().replaceAll(':', '.');
    final parts = cleaned.split('.');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 17) : 17;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    return DateTime(
      createdAt.year,
      createdAt.month,
      createdAt.day,
      hour,
      minute,
      0,
    );
  }

  bool get isExpired => !isVerified && DateTime.now().isAfter(deadline);

  String get effectiveStatus {
    final lower = status.toLowerCase();
    if (lower == 'cancelled' || lower == 'rejected' || lower == 'expired') {
      return 'cancelled';
    }
    if (isExpired) {
      return 'cancelled';
    }
    if (isVerified) {
      return 'verified';
    }
    return 'pending';
  }

  String get statusLabel {
    switch (effectiveStatus) {
      case 'verified':
        return 'Selesai Diverifikasi';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return 'Menunggu Diproses';
    }
  }

  double? get effectiveActualWeight {
    if (effectiveStatus == 'cancelled') return 0;
    return actualWeight;
  }

  int? get effectiveActualEarned {
    if (effectiveStatus == 'cancelled') return 0;
    return actualEarned;
  }

  factory TransactionDetailModel.fromMap(Map<String, dynamic> map) {
    final shopMap = (map['shops'] as Map<String, dynamic>?) ?? {};

    Map<String, dynamic> detailMap = {};
    final rawDetail = map['detail_deposit'];
    if (rawDetail is Map<String, dynamic>) {
      detailMap = rawDetail;
    } else if (rawDetail is List && rawDetail.isNotEmpty && rawDetail.first is Map<String, dynamic>) {
      detailMap = rawDetail.first as Map<String, dynamic>;
    }

    double? parseNullableDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString().replaceAll(',', '.'));
    }

    int? parseNullableInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.round();
      return int.tryParse(v.toString());
    }

    final rawAddr = (shopMap['address'] as String?)?.trim();
    final rawLink = (shopMap['link_address'] as String?)?.trim();
    final resolvedAddress = (rawAddr != null && rawAddr.isNotEmpty)
        ? rawAddr
        : ((rawLink != null && rawLink.isNotEmpty) ? rawLink : 'Lokasi drop point');

    return TransactionDetailModel(
      depositId: (map['id'] ?? '').toString(),
      transactionId: (map['id_transaksi'] ?? map['id'] ?? '').toString(),
      pickupCode: (map['pickup_code'] ?? '').toString().toUpperCase(),
      status: (map['status'] ?? 'pending').toString(),
      createdAt: DateTime.tryParse((map['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
      note: map['note'] as String?,
      shopName: (shopMap['name'] ?? 'Drop Point').toString(),
      shopAddress: resolvedAddress,
      shopLinkAddress: rawLink,
      shopClose: (shopMap['close'] ?? '17.00').toString(),
      pricePerKg: parseNullableInt(shopMap['price']) ?? 0,
      estimateWeight: parseNullableDouble(map['estimate_weight']) ?? 0,
      estimateEarned: parseNullableInt(map['estimate_earned']) ?? 0,
      actualWeight: parseNullableDouble(detailMap['actual_weight']),
      actualEarned: parseNullableInt(detailMap['actual_earned']),
      officerNote: detailMap['note'] as String?,
    );
  }
}