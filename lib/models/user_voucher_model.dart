import 'voucher_model.dart';

class UserVoucherModel {
  final String redemptionId;
  final String voucherCode;
  final String claimStatus;
  final DateTime redeemedAt;
  final VoucherModel voucher;

  const UserVoucherModel({
    required this.redemptionId,
    required this.voucherCode,
    required this.claimStatus,
    required this.redeemedAt,
    required this.voucher,
  });

  bool get isExpired {
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final expDay = DateTime(
      voucher.expired.year,
      voucher.expired.month,
      voucher.expired.day,
    );
    return voucher.status == 'expired' || today.isAfter(expDay);
  }

  bool get isRedeemed {
    final s = claimStatus.toLowerCase();
    return s == 'used' || s == 'redeemed' || s == 'claimed';
  }

  bool get isUsable => !isExpired && !isRedeemed;

  String get actionLabel {
    if (isRedeemed) return 'Redeemed';
    if (isExpired) return 'Expired';
    return 'Cek QR Code';
  }
}