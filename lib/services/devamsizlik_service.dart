import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/devamsizlik.dart';

class DevamsizlikService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<List<Devamsizlik>> devamsizliklariGetir(String ogrenciNo) async {
    final uri = Uri.parse(
      '$_temelAdres/api/ogrenciler/'
      '$ogrenciNo/devamsizliklar',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final decodedBody = jsonDecode(body);

      if (decodedBody is! List) {
        throw Exception('Devamsızlık bilgileri beklenen formatta gelmedi.');
      }

      return decodedBody
          .map(
            (json) =>
                Devamsizlik.fromJson(Map<String, dynamic>.from(json as Map)),
          )
          .toList();
    }

    String mesaj =
        'Devamsızlık bilgileri alınamadı '
        '(${response.statusCode}).';

    try {
      final hata = jsonDecode(body);

      if (hata is Map) {
        mesaj = hata['mesaj']?.toString() ?? mesaj;
      }
    } catch (_) {
      // Sunucudan JSON dışında bir cevap gelirse
      // varsayılan hata mesajını kullanır.
    }

    throw Exception(mesaj);
  }
}
