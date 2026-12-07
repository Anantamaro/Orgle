import 'package:supabase_flutter/supabase_flutter.dart';

class DepositService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<String>> fetchShopCategoryNames(String shopId) async {
    final rows = await _client
        .from('shop_waste_categories')
        .select('waste_categories(category_name)')
        .eq('shop_id', shopId);

    return rows
        .map((row) => row['waste_categories']?['category_name'] as String?)
        .whereType<String>()
        .toList();
  }

  Future<String> createDeposit({
    required String shopId,
    required double estimateWeight,
    required int estimateEarned,
    String? note,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('Pengguna belum login.');
    }

    final inserted = await _client
        .from('deposit')
        .insert({
          'id_user': userId,
          'id_shops': shopId,
          'estimate_weight': estimateWeight,
          'estimate_earned': estimateEarned,
          'note': (note != null && note.trim().isNotEmpty) ? note.trim() : null,
          'status': 'pending',
        })
        .select('id_transaksi')
        .single();

    return inserted['id_transaksi'].toString();
  }
}