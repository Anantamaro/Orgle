import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_detail_model.dart';

class TransactionService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<TransactionDetailModel> fetchByTransactionId(String transactionId) async {
    try {
      await _client.rpc('sync_expired_deposits');
    } catch (_) {
      // Abaikan jika RPC belum terpasang atau sesi belum login
    }

    final depositData = await _client
        .from('deposit')
        .select('''
          id,
          id_transaksi,
          pickup_code,
          status,
          created_at,
          note,
          estimate_weight,
          estimate_earned,
          shops (
            name,
            address,
            link_address,
            close,
            price
          )
        ''')
        .eq('id_transaksi', transactionId)
        .single();

    final depositId = depositData['id'];
    final detailRow = await _client
        .from('detail_deposit')
        .select('actual_weight, actual_earned, note')
        .eq('id_deposit', depositId)
        .maybeSingle();

    final mergedMap = {
      ...depositData,
      'detail_deposit': detailRow,
    };

    return TransactionDetailModel.fromMap(mergedMap);
  }
}