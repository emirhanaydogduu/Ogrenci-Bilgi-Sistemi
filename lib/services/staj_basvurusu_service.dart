import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/staj_basvurusu.dart';

class StajBasvurusuService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  Future<List<StajBasvurusu>> stajBasvurulariniGetir(String ogrenciNo) async {
    final Uri uri = Uri.parse(
      '$_temelAdres/api/staj-basvurulari/'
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
          'Staj başvuruları beklenen '
          'formatta gelmedi.',
        );
      }

      return decodedBody.map((dynamic veri) {
        if (veri is! Map) {
          throw Exception(
            'Staj başvurusu beklenen '
            'formatta gelmedi.',
          );
        }

        return StajBasvurusu.fromJson(Map<String, dynamic>.from(veri));
      }).toList();
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Staj başvuruları alınamadı '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<StajBasvurusu> stajBasvurusuOlustur({
    required String ogrenciNo,
    required String stajTuru,
    required String kurumAdi,
    required DateTime baslangicTarihi,
    required DateTime bitisTarihi,
    required int isGunu,
    String? aciklama,
  }) async {
    final Uri uri = Uri.parse(
      '$_temelAdres/api/staj-basvurulari',
    ).replace(queryParameters: {'ogrenciNo': ogrenciNo.trim()});

    final String? temizAciklama = aciklama?.trim();

    final Map<String, dynamic> istekGovdesi = {
      'stajTuru': stajTuru,
      'kurumAdi': kurumAdi.trim(),
      'baslangicTarihi': _apiTarihMetni(baslangicTarihi),
      'bitisTarihi': _apiTarihMetni(bitisTarihi),
      'isGunu': isGunu,
      'aciklama': temizAciklama == null || temizAciklama.isEmpty
          ? null
          : temizAciklama,
    };

    final http.Response response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(istekGovdesi),
        )
        .timeout(const Duration(seconds: 10));

    final String body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is! Map) {
        throw Exception(
          'Oluşturulan staj başvurusu '
          'beklenen formatta gelmedi.',
        );
      }

      return StajBasvurusu.fromJson(Map<String, dynamic>.from(decodedBody));
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Staj başvurusu oluşturulamadı '
            '(${response.statusCode}).',
      ),
    );
  }

  Future<StajBasvurusu> stajBasvurusunuIptalEt({
    required String ogrenciNo,
    required int basvuruId,
  }) async {
    final Uri uri = Uri.parse(
      '$_temelAdres/api/staj-basvurulari/'
      '$basvuruId/iptal',
    ).replace(queryParameters: {'ogrenciNo': ogrenciNo.trim()});

    final http.Response response = await http
        .put(uri)
        .timeout(const Duration(seconds: 10));

    final String body = utf8.decode(response.bodyBytes);

    if (response.statusCode == 200) {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is! Map) {
        throw Exception(
          'Güncellenen staj başvurusu '
          'beklenen formatta gelmedi.',
        );
      }

      return StajBasvurusu.fromJson(Map<String, dynamic>.from(decodedBody));
    }

    throw Exception(
      _hataMesajiniAl(
        body: body,
        varsayilanMesaj:
            'Staj başvurusu iptal edilemedi '
            '(${response.statusCode}).',
      ),
    );
  }

  String _apiTarihMetni(DateTime tarih) {
    final String yil = tarih.year.toString();

    final String ay = tarih.month.toString().padLeft(2, '0');

    final String gun = tarih.day.toString().padLeft(2, '0');

    return '$yil-$ay-$gun';
  }

  String _hataMesajiniAl({
    required String body,
    required String varsayilanMesaj,
  }) {
    if (body.trim().isEmpty) {
      return varsayilanMesaj;
    }

    try {
      final dynamic decodedBody = jsonDecode(body);

      if (decodedBody is Map) {
        final dynamic hataMesaji = decodedBody['hata'] ?? decodedBody['mesaj'];

        if (hataMesaji != null && hataMesaji.toString().trim().isNotEmpty) {
          return hataMesaji.toString().trim();
        }
      }
    } catch (_) {
      // JSON olmayan cevaplarda
      // varsayılan hata mesajı kullanılır.
    }

    return varsayilanMesaj;
  }
}
