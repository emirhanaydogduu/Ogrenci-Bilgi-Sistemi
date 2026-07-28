import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/harc_bilgisi.dart';

class HarcBilgisiService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<List<HarcBilgisi>> harcBilgileriniGetir(String ogrenciNo) async {
    final Uri uri = Uri.parse(
      '$_temelAdres/api/harc-bilgileri/'
      '${ogrenciNo.trim()}',
    );

    final http.Response response = await http
        .get(uri)
        .timeout(const Duration(seconds: 10));

    final String body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is! List) {
        throw Exception(
          'Harç bilgileri beklenen '
          'formatta gelmedi.',
        );
      }

      return decodedBody.map((dynamic veri) {
        if (veri is! Map) {
          throw Exception(
            'Harç kaydı beklenen '
            'formatta gelmedi.',
          );
        }

        return HarcBilgisi.fromJson(Map<String, dynamic>.from(veri));
      }).toList();
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Harç bilgileri alınamadı '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<HarcBilgisi> donemHarcBilgisiniGetir({
    required String ogrenciNo,
    required String donem,
  }) async {
    final Uri uri = Uri.parse(
      '$_temelAdres/api/harc-bilgileri/'
      '${ogrenciNo.trim()}/donem',
    ).replace(queryParameters: {'donem': donem.trim()});

    final http.Response response = await http
        .get(uri)
        .timeout(const Duration(seconds: 10));

    final String body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is! Map) {
        throw Exception(
          'Harç bilgisi beklenen '
          'formatta gelmedi.',
        );
      }

      return HarcBilgisi.fromJson(Map<String, dynamic>.from(decodedBody));
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Dönem harç bilgisi alınamadı '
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

        if (hataMesaji != null && hataMesaji.toString().trim().isNotEmpty) {
          return hataMesaji.toString();
        }
      }
    } catch (_) {
      // JSON dışında cevap gelirse
      // varsayılan mesaj kullanılır.
    }

    return varsayilanMesaj;
  }
}
