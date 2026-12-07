import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_item_model.dart';

class TransactionHistoryService {
  final SupabaseClient _client = Supabase.instance.client;

  DateTime _computeDeadline(DateTime createdAt, String closeStr) {
    final cleaned = closeStr.trim().replaceAll(':', '.');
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

  Future<List<TransactionItemModel>> fetchTransactionsByYear(int year) async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    try {
      await _client.rpc('sync_expired_deposits');
    } catch (_) {
      // Abaikan jika RPC belum terpasang atau sesi belum login
    }

    final startOfYear = DateTime(year, 1, 1).toUtc().toIso8601String();
    final startOfNextYear = DateTime(year + 1, 1, 1).toUtc().toIso8601String();

    final List<TransactionItemModel> results = [];

    final deposits = await _client
        .from('deposit')
        .select(
          'id, id_transaksi, estimate_weight, estimate_earned, status, created_at, shops(close)',
        )
        .eq('id_user', user.id)
        .gte('created_at', startOfYear)
        .lt('created_at', startOfNextYear)
        .order('created_at', ascending: false);

    final depositList = List.from(deposits);

    Map<String, Map<String, dynamic>> detailByDepositId = {};
    if (depositList.isNotEmpty) {
      final depositIds = depositList.map((e) => e['id'].toString()).toList();
      final details = await _client
          .from('detail_deposit')
          .select('id_deposit, actual_weight, actual_earned')
          .inFilter('id_deposit', depositIds);

      for (final d in List.from(details)) {
        final depId = d['id_deposit']?.toString();
        if (depId != null) {
          detailByDepositId[depId] = d;
        }
      }
    }

    for (final row in depositList) {
      final id = row['id'].toString();
      final txId = (row['id_transaksi'] ?? id).toString();
      final detail = detailByDepositId[id];
      final shopMap = row['shops'] as Map<String, dynamic>?;
      final closeStr = (shopMap?['close'] ?? '17.00').toString();

      final createdAt =
          DateTime.tryParse(row['created_at'].toString())?.toLocal() ??
              DateTime.now();
      final rawStatus = (row['status'] ?? 'pending').toString().toLowerCase();

      final hasActual =
          detail?['actual_weight'] != null || detail?['actual_earned'] != null;
      final isVerified =
          rawStatus == 'verified' || rawStatus == 'completed' || hasActual;
      final isPastDeadline =
          !isVerified && DateTime.now().isAfter(_computeDeadline(createdAt, closeStr));
      final isCancelled = rawStatus == 'cancelled' ||
          rawStatus == 'rejected' ||
          rawStatus == 'expired' ||
          isPastDeadline;

      if (isPastDeadline && rawStatus == 'pending') {
        try {
          await _client
              .from('deposit')
              .update({'status': 'cancelled'})
              .eq('id', id);
          await _client
              .from('detail_deposit')
              .update({'actual_weight': 0, 'actual_earned': 0})
              .eq('id_deposit', id);
        } catch (_) {
          // Abaikan jika kebijakan RLS belum mengizinkan update dari sisi client
        }
      }

      final rawWeight = isCancelled
          ? 0
          : (detail?['actual_weight'] ?? row['estimate_weight'] ?? 0);
      final weight = (rawWeight is num)
          ? rawWeight.toDouble()
          : double.tryParse(rawWeight.toString()) ?? 0;

      final coins = isCancelled
          ? 0
          : (() {
              final rawCoins =
                  detail?['actual_earned'] ?? row['estimate_earned'] ?? 0;
              if (rawCoins is num) return rawCoins.round();
              return int.tryParse(rawCoins.toString()) ?? 0;
            })();

      final weightLabel = weight == weight.roundToDouble()
          ? '${weight.toInt()}kg'
          : '${weight.toStringAsFixed(1).replaceAll('.', ',')}kg';

      results.add(
        TransactionItemModel(
          id: id,
          transactionId: txId,
          type: TransactionType.deposit,
          title: 'Deposito $weightLabel Limbah Organik',
          createdAt: createdAt,
          coinsAmount: coins,
          status:
              isCancelled ? 'cancelled' : (isVerified ? 'verified' : 'pending'),
        ),
      );
    }

    try {
      final voucherRows = await _client
          .from('redeem_vouchers')
          .select('id, id_voucher, voucher_code, coins_spent, created_at')
          .eq('id_user', user.id)
          .gte('created_at', startOfYear)
          .lt('created_at', startOfNextYear)
          .order('created_at', ascending: false);

      final redemptions = List.from(voucherRows);
      if (redemptions.isNotEmpty) {
        final voucherIds = redemptions
            .map((r) => (r['id_voucher'] ?? r['voucher_id'] ?? '').toString())
            .where((id) => id.isNotEmpty)
            .toSet()
            .toList();

        final voucherNames = <String, String>{};
        if (voucherIds.isNotEmpty) {
          final vouchers = await _client
              .from('voucher')
              .select('id, name_voucher')
              .inFilter('id', voucherIds);

          for (final v in List.from(vouchers)) {
            final vId = (v['id'] ?? '').toString();
            final vName = (v['name_voucher'] ?? 'Voucher').toString();
            if (vId.isNotEmpty) voucherNames[vId] = vName;
          }
        }

        for (final v in redemptions) {
          final vId = (v['id_voucher'] ?? v['voucher_id'] ?? '').toString();
          final voucherName = voucherNames[vId] ?? 'Voucher';
          final spentRaw = v['coins_spent'] ?? 0;
          final spent = ((spentRaw is num)
                  ? spentRaw.round()
                  : int.tryParse(spentRaw.toString()) ?? 0)
              .abs();

          results.add(
            TransactionItemModel(
              id: v['id'].toString(),
              type: TransactionType.voucher,
              title: 'Tukar $voucherName',
              createdAt:
                  DateTime.tryParse(v['created_at'].toString())?.toLocal() ??
                      DateTime.now(),
              coinsAmount: -spent,
              status: 'completed',
            ),
          );
        }
      }
    } catch (_) {
      // Abaikan jika tabel redeem_vouchers belum dibuat di database
    }

    results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return results;
  }

  Future<List<TransactionItemModel>> fetchRecentTransactions({int limit = 3}) async {
    final currentYear = DateTime.now().year;
    final items = await fetchTransactionsByYear(currentYear);
    if (items.length <= limit) return items;
    return items.take(limit).toList();
  }
}