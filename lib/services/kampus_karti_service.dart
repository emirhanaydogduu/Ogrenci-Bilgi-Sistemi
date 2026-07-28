import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/kampus_karti.dart';

class KampusKartiService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  static const Duration _zamanAsimi = Duration(seconds: 10);

  /*
   * Öğrencinin kampüs kartını getirir.
   *
   * GET:
   * /api/kampus-kartlari/{ogrenciNo}
   */
  Future<KampusKarti> kampusKartiniGetir(String ogrenciNo) async {
    final temizOgrenciNo = ogrenciNo.trim();

    if (temizOgrenciNo.isEmpty) {
      throw Exception('Öğrenci numarası boş olamaz.');
    }

    final uri = Uri.parse(
      '$_temelAdres/api/kampus-kartlari/'
      '${Uri.encodeComponent(temizOgrenciNo)}',
    );

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(_zamanAsimi);

      final responseBody = utf8.decode(response.bodyBytes);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final json = jsonDecode(responseBody);

        if (json is! Map<String, dynamic>) {
          throw Exception('Kampüs kartı verisi geçersiz formatta geldi.');
        }

        return KampusKarti.fromJson(json);
      }

      throw Exception(
        _hataMesajiniAl(responseBody, 'Kampüs kartı bilgisi alınamadı.'),
      );
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Lütfen tekrar deneyin.');
    } on FormatException {
      throw Exception('Sunucudan geçersiz bir yanıt geldi.');
    } on http.ClientException catch (hata) {
      throw Exception('Sunucuya bağlanılamadı: ${hata.message}');
    }
  }

  /*
   * Mevcut kart bakiyesinin üzerine tutar ekler.
   *
   * PUT:
   * /api/kampus-kartlari/{ogrenciNo}/bakiye-yukle
   */
  Future<KampusKarti> bakiyeYukle({
    required String ogrenciNo,
    required double tutar,
  }) async {
    final temizOgrenciNo = ogrenciNo.trim();

    if (temizOgrenciNo.isEmpty) {
      throw Exception('Öğrenci numarası boş olamaz.');
    }

    if (tutar <= 0) {
      throw Exception('Yüklenecek tutar sıfırdan büyük olmalıdır.');
    }

    final uri = Uri.parse(
      '$_temelAdres/api/kampus-kartlari/'
      '${Uri.encodeComponent(temizOgrenciNo)}/bakiye-yukle',
    );

    try {
      final response = await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({'tutar': tutar}),
          )
          .timeout(_zamanAsimi);

      return _kartCevabiniDonustur(
        response,
        'Kampüs kartına bakiye yüklenemedi.',
      );
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Lütfen tekrar deneyin.');
    } on FormatException {
      throw Exception('Sunucudan geçersiz bir yanıt geldi.');
    } on http.ClientException catch (hata) {
      throw Exception('Sunucuya bağlanılamadı: ${hata.message}');
    }
  }

  /*
   * Kart bakiyesini doğrudan belirtilen değere günceller.
   *
   * PUT:
   * /api/kampus-kartlari/{ogrenciNo}/bakiye
   */
  Future<KampusKarti> bakiyeGuncelle({
    required String ogrenciNo,
    required double yeniBakiye,
  }) async {
    final temizOgrenciNo = ogrenciNo.trim();

    if (temizOgrenciNo.isEmpty) {
      throw Exception('Öğrenci numarası boş olamaz.');
    }

    if (yeniBakiye < 0) {
      throw Exception('Kampüs kartı bakiyesi negatif olamaz.');
    }

    final uri = Uri.parse(
      '$_temelAdres/api/kampus-kartlari/'
      '${Uri.encodeComponent(temizOgrenciNo)}/bakiye',
    );

    try {
      final response = await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({'bakiye': yeniBakiye}),
          )
          .timeout(_zamanAsimi);

      return _kartCevabiniDonustur(
        response,
        'Kampüs kartı bakiyesi güncellenemedi.',
      );
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Lütfen tekrar deneyin.');
    } on FormatException {
      throw Exception('Sunucudan geçersiz bir yanıt geldi.');
    } on http.ClientException catch (hata) {
      throw Exception('Sunucuya bağlanılamadı: ${hata.message}');
    }
  }

  /*
   * Kartı aktif veya pasif hale getirir.
   *
   * PUT:
   * /api/kampus-kartlari/{ogrenciNo}/durum
   */
  Future<KampusKarti> kartDurumunuGuncelle({
    required String ogrenciNo,
    required bool aktifMi,
  }) async {
    final temizOgrenciNo = ogrenciNo.trim();

    if (temizOgrenciNo.isEmpty) {
      throw Exception('Öğrenci numarası boş olamaz.');
    }

    final uri = Uri.parse(
      '$_temelAdres/api/kampus-kartlari/'
      '${Uri.encodeComponent(temizOgrenciNo)}/durum',
    );

    try {
      final response = await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({'aktifMi': aktifMi}),
          )
          .timeout(_zamanAsimi);

      return _kartCevabiniDonustur(
        response,
        'Kampüs kartı durumu güncellenemedi.',
      );
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Lütfen tekrar deneyin.');
    } on FormatException {
      throw Exception('Sunucudan geçersiz bir yanıt geldi.');
    } on http.ClientException catch (hata) {
      throw Exception('Sunucuya bağlanılamadı: ${hata.message}');
    }
  }

  KampusKarti _kartCevabiniDonustur(
    http.Response response,
    String varsayilanHataMesaji,
  ) {
    final responseBody = utf8.decode(response.bodyBytes);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(responseBody);

      if (json is! Map<String, dynamic>) {
        throw Exception('Kampüs kartı verisi geçersiz formatta geldi.');
      }

      return KampusKarti.fromJson(json);
    }

    throw Exception(_hataMesajiniAl(responseBody, varsayilanHataMesaji));
  }

  String _hataMesajiniAl(String responseBody, String varsayilanMesaj) {
    if (responseBody.trim().isEmpty) {
      return varsayilanMesaj;
    }

    try {
      final json = jsonDecode(responseBody);

      if (json is Map<String, dynamic>) {
        final hata = json['hata']?.toString().trim();

        if (hata != null && hata.isNotEmpty) {
          return hata;
        }

        final mesaj = json['mesaj']?.toString().trim();

        if (mesaj != null && mesaj.isNotEmpty) {
          return mesaj;
        }
      }
    } catch (_) {
      // Yanıt JSON değilse varsayılan hata mesajı kullanılır.
    }

    return varsayilanMesaj;
  }
}
