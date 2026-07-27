import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ogrenci_ders_secimi.dart';

class OgrenciDersSecimiService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<List<OgrenciDersSecimi>> ogrencininSecimleriniGetir(
    String ogrenciNo,
  ) async {
    final uri = Uri.parse(
      '$_temelAdres/api/ders-secimleri/'
      '${ogrenciNo.trim()}',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final decodedBody = jsonDecode(body);

      if (decodedBody is! List) {
        throw Exception('Ders seçimleri beklenen formatta gelmedi.');
      }

      return decodedBody
          .map(
            (json) => OgrenciDersSecimi.fromJson(
              Map<String, dynamic>.from(json as Map),
            ),
          )
          .toList();
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Ders seçimleri alınamadı '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<OgrenciDersSecimi> dersSec({
    required String ogrenciNo,
    required int dersId,
  }) async {
    final uri = Uri.parse('$_temelAdres/api/ders-secimleri').replace(
      queryParameters: {
        'ogrenciNo': ogrenciNo.trim(),
        'dersId': dersId.toString(),
      },
    );

    final response = await http.post(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decodedBody = jsonDecode(body);

      if (decodedBody is! Map) {
        throw Exception(
          'Kaydedilen ders seçimi '
          'beklenen formatta gelmedi.',
        );
      }

      return OgrenciDersSecimi.fromJson(Map<String, dynamic>.from(decodedBody));
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Ders seçimi kaydedilemedi '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<void> dersSeciminiKaldir({
    required String ogrenciNo,
    required int dersId,
  }) async {
    final uri = Uri.parse('$_temelAdres/api/ders-secimleri').replace(
      queryParameters: {
        'ogrenciNo': ogrenciNo.trim(),
        'dersId': dersId.toString(),
      },
    );

    final response = await http
        .delete(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 204) {
      return;
    }

    final body = utf8.decode(response.bodyBytes);

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Ders seçimi kaldırılamadı '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<List<OgrenciDersSecimi>> danismanaGonder(String ogrenciNo) async {
    final uri = Uri.parse(
      '$_temelAdres/api/ders-secimleri/'
      'danismana-gonder/${ogrenciNo.trim()}',
    );

    final response = await http.put(uri).timeout(const Duration(seconds: 10));

    final body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final decodedBody = jsonDecode(body);

      if (decodedBody is! List) {
        throw Exception(
          'Danışman onayı cevabı '
          'beklenen formatta gelmedi.',
        );
      }

      return decodedBody
          .map(
            (json) => OgrenciDersSecimi.fromJson(
              Map<String, dynamic>.from(json as Map),
            ),
          )
          .toList();
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Ders seçimleri danışmana gönderilemedi '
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
      final decodedBody = jsonDecode(body);

      if (decodedBody is Map) {
        final hataMesaji = decodedBody['hata'] ?? decodedBody['mesaj'];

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
