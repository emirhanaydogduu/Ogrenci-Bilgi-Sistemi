import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ders_programi.dart';

class DersProgramiService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<List<DersProgrami>> dersPrograminiGetir(String ogrenciNo) async {
    final uri = Uri.parse(
      '$_temelAdres/api/ogrenciler/$ogrenciNo/ders-programi',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final jsonListesi = jsonDecode(body) as List<dynamic>;

      return jsonListesi
          .map((json) => DersProgrami.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    String mesaj = 'Ders programı alınamadı (${response.statusCode}).';

    try {
      final hata = jsonDecode(body) as Map<String, dynamic>;
      mesaj = hata['mesaj'] as String? ?? mesaj;
    } catch (_) {}

    throw Exception(mesaj);
  }
}
