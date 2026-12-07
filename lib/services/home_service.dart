import 'package:supabase_flutter/supabase_flutter.dart';

class HomeSummary {
  final String nama;
  final int coinsAmount;

  const HomeSummary({
    required this.nama,
    required this.coinsAmount,
  });
}

class HomeService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<HomeSummary> fetchHomeSummary() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('User belum login');
    }

    final userRow = await _client
        .from('users')
        .select('nama')
        .eq('id', user.id)
        .maybeSingle();

    final coinRow = await _client
        .from('coins')
        .select('amount')
        .eq('id', user.id)
        .maybeSingle();

    final nama = (userRow?['nama'] as String?)?.trim();
    final amount = (coinRow?['amount'] as num?)?.toInt() ?? 0;

    return HomeSummary(
      nama: (nama == null || nama.isEmpty) ? 'Pengguna' : nama,
      coinsAmount: amount,
    );
  }
}