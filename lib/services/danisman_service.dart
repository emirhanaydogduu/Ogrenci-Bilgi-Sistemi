import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/danisman.dart';
class DanismanService {
  static const String _temelAdres = 'http://10.0.2.2:8080';
  Future<Danisman> danismanGetir(String ogrenciNo) async {
    final uri = Uri.parse('$_temelAdres/api/ogrenciler/$ogrenciNo/danisman');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    final body = utf8.decode(response.bodyBytes);
    if (response.statusCode == 200) {
      return Danisman.fromJson(jsonDecode(body) as Map<String, dynamic>);
    }
    String mesaj = 'Danışman bilgileri alınamadı (${response.statusCode}).';
    try {
      final hata = jsonDecode(body) as Map<String, dynamic>;
      mesaj = hata['mesaj'] as String? ?? mesaj;
    } catch (_) {}
    throw Exception(mesaj);
  }
}
