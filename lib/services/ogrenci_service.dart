import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ogrenci_profil.dart';

class OgrenciService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<OgrenciProfil> profilGetir(String ogrenciNo) async {
    final url = Uri.parse('$_temelAdres/api/ogrenciler/$ogrenciNo/profil');
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      return OgrenciProfil.fromJson(jsonDecode(body) as Map<String, dynamic>);
    }

    String mesaj = 'Öğrenci profili alınamadı.';
    try {
      final hata = jsonDecode(body) as Map<String, dynamic>;
      mesaj = hata['mesaj']?.toString() ?? mesaj;
    } catch (_) {}
    throw Exception(mesaj);
  }
}
