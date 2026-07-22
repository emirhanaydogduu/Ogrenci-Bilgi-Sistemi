import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/akademik_takvim.dart';

class AkademikTakvimService {
  static const String baseUrl = 'http://10.0.2.2:8080';

  Future<List<AkademikTakvim>> akademikTakvimiGetir() async {
    final response = await http.get(Uri.parse('$baseUrl/api/akademik-takvim'));

    if (response.statusCode != 200) {
      throw Exception('Akademik takvim alınamadı (${response.statusCode})');
    }

    final List<dynamic> jsonListe = jsonDecode(utf8.decode(response.bodyBytes));

    return jsonListe
        .map((json) => AkademikTakvim.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
