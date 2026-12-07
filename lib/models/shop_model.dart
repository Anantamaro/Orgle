class ShopModel {
  final String id;
  final String name;
  final String? email;
  final String? photo;
  final int price;
  final String open;
  final String close;
  final String? linkAddress;
  final String? address;
  final bool isOpen;

  const ShopModel({
    required this.id,
    required this.name,
    this.email,
    this.photo,
    required this.price,
    required this.open,
    required this.close,
    this.linkAddress,
    this.address,
    required this.isOpen,
  });

  factory ShopModel.fromMap(Map<String, dynamic> map) {
    final rawPrice = map['price'];
    final parsedPrice = rawPrice is int
        ? rawPrice
        : int.tryParse(rawPrice?.toString() ?? '0') ?? 0;

    return ShopModel(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      email: map['email'] as String?,
      photo: map['photo'] as String?,
      price: parsedPrice,
      open: (map['open'] ?? '08.00').toString(),
      close: (map['close'] ?? '17.00').toString(),
      linkAddress: map['link_address'] as String?,
      address: map['address'] as String?,
      isOpen: map['is_open'] as bool? ?? true,
    );
  }

  static int? _parseTimeToMinutes(String rawTime) {
    final cleaned = rawTime.trim().replaceAll(':', '.');
    final parts = cleaned.split('.');
    if (parts.length < 2) return null;

    final hour = int.tryParse(parts[0].trim());
    final minute = int.tryParse(parts[1].trim());
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;

    return hour * 60 + minute;
  }

  /// Mengecek apakah drop point buka berdasarkan waktu perangkat saat ini
  /// dan kolom `open` serta `close` (format mis. `08.00` atau `17:00`).
  bool isOpenAt(DateTime now) {
    if (!isOpen) return false;

    final openMinutes = _parseTimeToMinutes(open);
    final closeMinutes = _parseTimeToMinutes(close);
    if (openMinutes == null || closeMinutes == null) return isOpen;

    final nowMinutes = now.hour * 60 + now.minute;

    // Jika jam tutup lebih kecil dari jam buka (mis. 20.00 sampai 04.00)
    if (closeMinutes < openMinutes) {
      return nowMinutes >= openMinutes || nowMinutes < closeMinutes;
    }

    // Jam buka normal dalam hari yang sama: [open, close)
    return nowMinutes >= openMinutes && nowMinutes < closeMinutes;
  }

  bool get isCurrentlyOpen => isOpenAt(DateTime.now());
}