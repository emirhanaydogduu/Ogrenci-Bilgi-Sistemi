import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/mezuniyet_durumu.dart';

class MezuniyetDurumuService {
  static const String _temelAdres = 'http://10.0.2.2:8080';
  static const Duration _zamanAsimi = Duration(seconds: 10);

  Future<MezuniyetDurumu> mezuniyetDurumunuGetir(
    String ogrenciNo,
  ) async {
    final String temizOgrenciNo = ogrenciNo.trim();

    if (temizOgrenciNo.isEmpty) {
      throw Exception('Öğrenci numarası boş olamaz.');
    }

    final Uri uri = Uri.parse(
      '$_temelAdres/api/mezuniyet-durumlari/'
      '${Uri.encodeComponent(temizOgrenciNo)}',
    );

    try {
      final http.Response response = await http
          .get(
            uri,
            headers: const {'Accept': 'application/json'},
          )
          .timeout(_zamanAsimi);

      final String responseBody = utf8.decode(response.bodyBytes);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic jsonVerisi = jsonDecode(responseBody);

        if (jsonVerisi is! Map<String, dynamic>) {
          throw const FormatException(
            'Mezuniyet durumu geçersiz formatta geldi.',
          );
        }

        return MezuniyetDurumu.fromJson(jsonVerisi);
      }

      throw Exception(
        _hataMesajiniAl(
          responseBody,
          'Mezuniyet durumu alınamadı.',
        ),
      );
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Lütfen tekrar deneyin.');
    } on FormatException catch (hata) {
      throw Exception(hata.message);
    } on http.ClientException catch (hata) {
      throw Exception('Sunucuya bağlanılamadı: ${hata.message}');
    }
  }

  String _hataMesajiniAl(
    String responseBody,
    String varsayilanMesaj,
  ) {
    if (responseBody.trim().isEmpty) {
      return varsayilanMesaj;
    }

    try {
      final dynamic jsonVerisi = jsonDecode(responseBody);

      if (jsonVerisi is Map<String, dynamic>) {
        final String? hata = jsonVerisi['hata']?.toString().trim();
        if (hata != null && hata.isNotEmpty) {
          return hata;
        }

        final String? mesaj = jsonVerisi['mesaj']?.toString().trim();
        if (mesaj != null && mesaj.isNotEmpty) {
          return mesaj;
        }

        final String? message = jsonVerisi['message']?.toString().trim();
        if (message != null && message.isNotEmpty) {
          return message;
        }
      }
    } catch (_) {
      // JSON olmayan hata yanıtlarında varsayılan mesaj kullanılır.
    }

    return varsayilanMesaj;
  }
}
