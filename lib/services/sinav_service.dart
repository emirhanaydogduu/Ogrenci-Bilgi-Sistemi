import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/sinav.dart';

class SinavService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<List<Sinav>> sinavlariGetir(String ogrenciNo) async {
    final uri = Uri.parse('$_temelAdres/api/ogrenciler/$ogrenciNo/sinavlar');

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final decodedBody = jsonDecode(body);

      if (decodedBody is! List) {
        throw Exception('Sınav bilgileri beklenen formatta gelmedi.');
      }

      return decodedBody
          .map((json) => Sinav.fromJson(Map<String, dynamic>.from(json as Map)))
          .toList();
    }

    String mesaj = 'Sınav bilgileri alınamadı (${response.statusCode}).';

    try {
      final hata = jsonDecode(body);

      if (hata is Map<String, dynamic>) {
        mesaj = hata['mesaj']?.toString() ?? mesaj;
      }
    } catch (_) {}

    throw Exception(mesaj);
  }
}
