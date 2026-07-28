import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/anket.dart';

class AnketService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<List<Anket>> anketleriGetir(String ogrenciNo) async {
    final uri = Uri.parse(
      '$_temelAdres/api/anketler/'
      '${ogrenciNo.trim()}',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is! List) {
        throw Exception('Anketler beklenen formatta gelmedi.');
      }

      return decodedBody
          .map((json) => Anket.fromJson(Map<String, dynamic>.from(json as Map)))
          .toList();
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Anketler alınamadı '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<void> anketiTamamla({
    required String ogrenciNo,
    required int anketId,
    required int dersPuani,
    required int hocaPuani,
    String? gorus,
  }) async {
    final uri = Uri.parse(
      '$_temelAdres/api/anketler/'
      '$anketId/cevapla',
    ).replace(queryParameters: {'ogrenciNo': ogrenciNo.trim()});

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({
            'dersPuani': dersPuani,
            'hocaPuani': hocaPuani,
            'gorus': gorus?.trim().isEmpty == true ? null : gorus?.trim(),
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return;
    }

    final body = utf8.decode(response.bodyBytes);

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Anket kaydedilemedi '
            '(${response.statusCode}).',
      ),
    );
  }

  String _hataMesajiniAl({
    required String body,
    required String varsayilanMesaj,
  }) {
    if (body.isEmpty) {
      return varsayilanMesaj;
    }

    try {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is Map) {
        final dynamic hataMesaji = decodedBody['hata'] ?? decodedBody['mesaj'];

        if (hataMesaji != null && hataMesaji.toString().isNotEmpty) {
          return hataMesaji.toString();
        }
      }
    } catch (_) {
      // Sunucu JSON dışında cevap verirse
      // varsayılan hata mesajı kullanılır.
    }

    return varsayilanMesaj;
  }
}
