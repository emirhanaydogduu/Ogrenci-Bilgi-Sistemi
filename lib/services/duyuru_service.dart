import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/duyuru.dart';

class DuyuruService {
  static const String _baseUrl = 'http://10.0.2.2:8080';

  Future<List<Duyuru>> duyurulariGetir(String ogrenciNo) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/api/ogrenciler/$ogrenciNo/duyurular'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Duyurular alınamadı (${response.statusCode}).');
    }

    final liste = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return liste
        .map((e) => Duyuru.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> okunduIsaretle(String ogrenciNo, int duyuruId) async {
    final response = await http
        .patch(Uri.parse(
          '$_baseUrl/api/ogrenciler/$ogrenciNo/duyurular/$duyuruId/okundu',
        ))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 204) {
      throw Exception('Duyuru güncellenemedi (${response.statusCode}).');
    }
  }
}
