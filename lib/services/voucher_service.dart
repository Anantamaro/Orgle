import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/voucher_model.dart';
import '../models/user_voucher_model.dart';

class VoucherService {
  final SupabaseClient _client = Supabase.instance.client;

  
  Future<int> fetchUserCoins() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      debugPrint('COINS ERROR: User belum login');
      return 0;
    }

    try {
      debugPrint('COINS USER ID: ${user.id}');

      final row = await _client
          .from('coins')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      debugPrint('COINS DATA: $row');

      if (row == null) {
        debugPrint('COINS: Data user tidak ditemukan');
        return 0;
      }

      final val = row['balance'] ??
          row['coins'] ??
          row['total_coins'] ??
          row['amount'] ??
          row['points'] ??
          0;

      debugPrint('COINS VALUE: $val');

      if (val is num) return val.round();

      return int.tryParse(val.toString()) ?? 0;
    } on PostgrestException catch (e) {
      debugPrint('SUPABASE ERROR: ${e.message}');
      debugPrint('ERROR CODE: ${e.code}');
      debugPrint('ERROR DETAILS: ${e.details}');
      debugPrint('ERROR HINT: ${e.hint}');
      rethrow;
    } catch (e) {
      debugPrint('FETCH COINS ERROR: $e');
      rethrow;
    }
  }

  Future<List<VoucherModel>> fetchAvailableVouchers() async {
    final rows = await _client
        .from('voucher')
        .select(
          'id, name_voucher, partner_name, description, image_url, quota, expired, price, status',
        )
        .eq('status', 'active')
        .gt('quota', 0)
        .order('created_at', ascending: false);

    return rows
      .cast<Map<String, dynamic>>()
      .map((v) => VoucherModel.fromMap(v))
      .where((v) => v.isAvailable)
      .toList();
  }

  Future<List<UserVoucherModel>> fetchUserVouchers() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      debugPrint('fetchUserVouchers: currentUser is null');
      return [];
    }

    try {
      final redeemedRows = await _client
          .from('redeem_vouchers')
          .select()
          .eq('id_user', user.id)
          .order('created_at', ascending: false);

      final redemptions = List.from(redeemedRows);
      debugPrint('fetchUserVouchers count: ${redemptions.length}');
      if (redemptions.isEmpty) return [];

      final voucherIds = redemptions
          .map((r) => (r['id_voucher'] ?? r['voucher_id'] ?? '').toString())
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      final voucherMap = <String, VoucherModel>{};
      if (voucherIds.isNotEmpty) {
        final voucherRows = await _client
            .from('voucher')
            .select(
              'id, name_voucher, partner_name, description, image_url, quota, expired, price, status',
            )
            .inFilter('id', voucherIds);

        for (final raw in List.from(voucherRows)) {
          final model = VoucherModel.fromMap(raw);
          voucherMap[model.id] = model;
        }
      }

      final result = <UserVoucherModel>[];
      for (final row in redemptions) {
        final vId = (row['id_voucher'] ?? row['voucher_id'] ?? '').toString();
        final voucherModel = voucherMap[vId];
        if (voucherModel == null) {
          debugPrint('fetchUserVouchers: voucher not found for id=$vId');
          continue;
        }

        final code = (row['voucher_code'] ?? row['id'] ?? '').toString();
        result.add(
          UserVoucherModel(
            redemptionId: row['id'].toString(),
            voucherCode: code,
            claimStatus: (row['status'] ?? 'active').toString(),
            redeemedAt:
                DateTime.tryParse((row['created_at'] ?? '').toString())
                    ?.toLocal() ??
                DateTime.now(),
            voucher: voucherModel,
          ),
        );
      }

      return result;
    } catch (e, st) {
      debugPrint('fetchUserVouchers error: $e');
      debugPrint('$st');
      return [];
    }
  }

  Future redeemVoucher(String voucherId) async {
    final response = await _client.rpc(
      'redeem_voucher',
      params: {'p_voucher_id': voucherId},
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }
    return <String, dynamic>{};
  }
}