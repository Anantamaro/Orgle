class VoucherModel {
  final String id;
  final String nameVoucher;
  final String partnerName;
  final String? description;
  final String? imageUrl;
  final int quota;
  final int initialQuota;
  final DateTime expired;
  final int price;
  final String status;

  const VoucherModel({
    required this.id,
    required this.nameVoucher,
    required this.partnerName,
    this.description,
    this.imageUrl,
    required this.quota,
    int? initialQuota,
    required this.expired,
    required this.price,
    required this.status,
  }) : initialQuota = initialQuota ?? quota;

  factory VoucherModel.fromMap(Map<String, dynamic> map) {
    final rawQuota = map['quota'] ?? 0;
    final rawInitial = map['initial_quota'] ?? rawQuota;
    final rawPrice = map['price'] ?? 0;

    final parsedQuota =
        rawQuota is num ? rawQuota.toInt() : int.tryParse(rawQuota.toString()) ?? 0;
    final parsedInitial = rawInitial is num
        ? rawInitial.toInt()
        : int.tryParse(rawInitial.toString()) ?? parsedQuota;

    return VoucherModel(
      id: map['id'].toString(),
      nameVoucher: (map['name_voucher'] ?? '').toString(),
      partnerName: (map['partner_name'] ?? '').toString(),
      description: map['description']?.toString(),
      imageUrl: map['image_url']?.toString(),
      quota: parsedQuota,
      initialQuota: parsedInitial > 0 ? parsedInitial : parsedQuota,
      expired: DateTime.tryParse(map['expired'].toString()) ?? DateTime.now(),
      price: rawPrice is num ? rawPrice.toInt() : int.tryParse(rawPrice.toString()) ?? 0,
      status: (map['status'] ?? 'active').toString().toLowerCase(),
    );
  }

  bool get isAvailable {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final expDay = DateTime(expired.year, expired.month, expired.day);
    return status == 'active' && quota > 0 && !today.isAfter(expDay);
  }
}