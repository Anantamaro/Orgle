import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/article_model.dart';

class ArticleService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<ArticleModel>> fetchArticles({String query = ''}) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      final rows = await _client
          .from('articles')
          .select('id, title, content, image_url, created_at')
          .order('created_at', ascending: false);

      return rows
          .map<ArticleModel>((row) => ArticleModel.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    }

    final rows = await _client
        .from('articles')
        .select('id, title, content, image_url, created_at')
        .ilike('title', '%$trimmed%')
        .order('created_at', ascending: false);

    return rows
        .map<ArticleModel>((row) => ArticleModel.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }
}