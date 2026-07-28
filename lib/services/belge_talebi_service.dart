import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/belge_talebi.dart';

class BelgeTalebiService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<List<BelgeTalebi>> belgeTalepleriniGetir(String ogrenciNo) async {
    final uri = Uri.parse(
      '$_temelAdres/api/belge-talepleri/'
      '${ogrenciNo.trim()}',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is! List) {
        throw Exception(
          'Belge talepleri beklenen '
          'formatta gelmedi.',
        );
      }

      return decodedBody
          .map(
            (json) =>
                BelgeTalebi.fromJson(Map<String, dynamic>.from(json as Map)),
          )
          .toList();
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Belge talepleri alınamadı '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<BelgeTalebi> belgeTalebiOlustur({
    required String ogrenciNo,
    required String belgeTuru,
    String? aciklama,
  }) async {
    final uri = Uri.parse(
      '$_temelAdres/api/belge-talepleri',
    ).replace(queryParameters: {'ogrenciNo': ogrenciNo.trim()});

    final String? temizAciklama = aciklama?.trim();

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({
            'belgeTuru': belgeTuru,
            'aciklama': temizAciklama == null || temizAciklama.isEmpty
                ? null
                : temizAciklama,
          }),
        )
        .timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is! Map) {
        throw Exception(
          'Oluşturulan belge talebi '
          'beklenen formatta gelmedi.',
        );
      }

      return BelgeTalebi.fromJson(Map<String, dynamic>.from(decodedBody));
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Belge talebi oluşturulamadı '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<BelgeTalebi> belgeTalebiniIptalEt({
    required String ogrenciNo,
    required int talepId,
  }) async {
    final uri = Uri.parse(
      '$_temelAdres/api/belge-talepleri/'
      '$talepId/iptal',
    ).replace(queryParameters: {'ogrenciNo': ogrenciNo.trim()});

    final response = await http.put(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is! Map) {
        throw Exception(
          'Güncellenen belge talebi '
          'beklenen formatta gelmedi.',
        );
      }

      return BelgeTalebi.fromJson(Map<String, dynamic>.from(decodedBody));
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Belge talebi iptal edilemedi '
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
      // Sunucudan JSON dışında cevap gelirse
      // varsayılan hata mesajı kullanılır.
    }

    return varsayilanMesaj;
  }
}
