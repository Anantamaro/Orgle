import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/shop_model.dart';

class ShopService {
  final SupabaseClient _client = Supabase.instance.client;

  static const _findColumns =
      'id, name, photo, price, open, close, link_address, address, is_open';

  Future<List<ShopModel>> fetchShops({String query = ''}) async {
    final trimmed = query.trim();

    final rows = trimmed.isEmpty
        ? await _client
            .from('shops')
            .select(_findColumns)
            .order('created_at', ascending: true)
        : await _client
            .from('shops')
            .select(_findColumns)
            .ilike('name', '%$trimmed%')
            .order('created_at', ascending: true);

    return rows
        .map<ShopModel>((row) => ShopModel.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }
}