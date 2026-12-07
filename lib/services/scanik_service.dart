import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/scan_result_data.dart';

class ScanikService {
  static const String _apiKey = 'AQ.Ab8RN6Jr3N3NZqjtFUONZdCX7qYfZgyZGnYGT0zkTZzNDkCBxQ';
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent';

  Future<ScanResultData> analyzeImage({
    required Uint8List imageBytes,
    String mimeType = 'image/jpeg',
  }) async {
    final base64Image = base64Encode(imageBytes);

    const prompt = '''
Analisis gambar sampah/bahan organik ini dalam Bahasa Indonesia.
Kembalikan HANYA JSON valid dengan struktur:
{
  "categoryTitle": "judul singkat jenis sampah organik",
  "summary": "deskripsi singkat bahan yang terlihat",
  "steps": [
    { "title": "judul langkah 1", "description": "penjelasan singkat langkah 1" },
    { "title": "judul langkah 2", "description": "penjelasan singkat langkah 2" },
    { "title": "judul langkah 3", "description": "penjelasan singkat langkah 3" }
  ],
  "extraOption": "opsi pengolahan tambahan singkat seperti eco-enzyme atau kompos"
}
''';

    final uri = Uri.parse('$_endpoint?key=$_apiKey');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'inlineData': {
                  'mimeType': mimeType,
                  'data': base64Image,
                },
              },
              {'text': prompt},
            ],
          },
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini error (${response.statusCode}): ${response.body}');
    }

    final outerJson = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = outerJson['candidates'] as List<dynamic>? ?? [];
    if (candidates.isEmpty) {
      throw Exception('Tidak ada respons dari Gemini');
    }

    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>? ?? [];
    final rawText = (parts.isNotEmpty ? parts.first['text'] : '{}').toString();

    final parsedResult = jsonDecode(rawText) as Map<String, dynamic>;
    return ScanResultData.fromJson(parsedResult);
  }
}