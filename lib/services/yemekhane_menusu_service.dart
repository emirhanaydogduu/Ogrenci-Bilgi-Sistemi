import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/yemekhane_menusu.dart';

class YemekhaneMenusuService {
  static const String _temelAdres = 'http://10.0.2.2:8080';

  static const Duration _zamanAsimi = Duration(seconds: 10);

  /*
   * Bugünün aktif yemekhane menüsünü getirir.
   *
   * GET:
   * /api/yemekhane-menuleri/bugun
   */
  Future<YemekhaneMenusu> bugununMenusunuGetir() async {
    final uri = Uri.parse('$_temelAdres/api/yemekhane-menuleri/bugun');

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(_zamanAsimi);

      return _menuCevabiniDonustur(
        response,
        'Bugünün yemekhane menüsü alınamadı.',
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
   * Belirtilen tarihin aktif menüsünü getirir.
   *
   * GET:
   * /api/yemekhane-menuleri/tarih?tarih=2026-07-27
   */
  Future<YemekhaneMenusu> tariheGoreMenuGetir(DateTime tarih) async {
    final tarihMetni = _apiTarihFormati(tarih);

    final uri = Uri.parse(
      '$_temelAdres/api/yemekhane-menuleri/tarih',
    ).replace(queryParameters: {'tarih': tarihMetni});

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(_zamanAsimi);

      return _menuCevabiniDonustur(
        response,
        '$tarihMetni tarihli yemekhane menüsü alınamadı.',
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
   * Belirtilen tarih aralığındaki aktif menüleri getirir.
   *
   * GET:
   * /api/yemekhane-menuleri/aralik
   */
  Future<List<YemekhaneMenusu>> tarihAraligindakiMenuleriGetir({
    required DateTime baslangicTarihi,
    required DateTime bitisTarihi,
  }) async {
    final temizBaslangic = DateTime(
      baslangicTarihi.year,
      baslangicTarihi.month,
      baslangicTarihi.day,
    );

    final temizBitis = DateTime(
      bitisTarihi.year,
      bitisTarihi.month,
      bitisTarihi.day,
    );

    if (temizBitis.isBefore(temizBaslangic)) {
      throw Exception('Bitiş tarihi başlangıç tarihinden önce olamaz.');
    }

    final uri = Uri.parse('$_temelAdres/api/yemekhane-menuleri/aralik').replace(
      queryParameters: {
        'baslangicTarihi': _apiTarihFormati(temizBaslangic),
        'bitisTarihi': _apiTarihFormati(temizBitis),
      },
    );

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(_zamanAsimi);

      final responseBody = utf8.decode(response.bodyBytes);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final json = jsonDecode(responseBody);

        if (json is! List) {
          throw Exception('Yemekhane menüsü listesi geçersiz formatta geldi.');
        }

        return json
            .whereType<Map<String, dynamic>>()
            .map(YemekhaneMenusu.fromJson)
            .toList();
      }

      throw Exception(
        _hataMesajiniAl(responseBody, 'Yemekhane menüleri alınamadı.'),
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
   * Yeni yemekhane menüsü oluşturur.
   *
   * POST:
   * /api/yemekhane-menuleri
   */
  Future<YemekhaneMenusu> menuOlustur({
    required DateTime tarih,
    required String baslangicYemegi,
    required String anaYemek,
    required String yardimciYemek,
    required String tatliVeyaMeyve,
    String? vejetaryenYemek,
    required int kalori,
    bool aktifMi = true,
  }) async {
    final temizBaslangicYemegi = baslangicYemegi.trim();
    final temizAnaYemek = anaYemek.trim();
    final temizYardimciYemek = yardimciYemek.trim();
    final temizTatliVeyaMeyve = tatliVeyaMeyve.trim();
    final temizVejetaryenYemek = vejetaryenYemek?.trim();

    if (temizBaslangicYemegi.isEmpty) {
      throw Exception('Başlangıç yemeği boş olamaz.');
    }

    if (temizAnaYemek.isEmpty) {
      throw Exception('Ana yemek boş olamaz.');
    }

    if (temizYardimciYemek.isEmpty) {
      throw Exception('Yardımcı yemek boş olamaz.');
    }

    if (temizTatliVeyaMeyve.isEmpty) {
      throw Exception('Tatlı veya meyve boş olamaz.');
    }

    if (kalori <= 0) {
      throw Exception('Kalori değeri sıfırdan büyük olmalıdır.');
    }

    final uri = Uri.parse('$_temelAdres/api/yemekhane-menuleri');

    final body = {
      'tarih': _apiTarihFormati(tarih),
      'baslangicYemegi': temizBaslangicYemegi,
      'anaYemek': temizAnaYemek,
      'yardimciYemek': temizYardimciYemek,
      'tatliVeyaMeyve': temizTatliVeyaMeyve,
      'vejetaryenYemek':
          temizVejetaryenYemek == null || temizVejetaryenYemek.isEmpty
          ? null
          : temizVejetaryenYemek,
      'kalori': kalori,
      'aktifMi': aktifMi,
    };

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(_zamanAsimi);

      return _menuCevabiniDonustur(
        response,
        'Yemekhane menüsü oluşturulamadı.',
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
   * Mevcut yemekhane menüsünü günceller.
   *
   * PUT:
   * /api/yemekhane-menuleri/{menuId}
   */
  Future<YemekhaneMenusu> menuGuncelle({
    required int menuId,
    required YemekhaneMenusu menu,
  }) async {
    if (menuId <= 0) {
      throw Exception('Geçersiz menü kimliği.');
    }

    final uri = Uri.parse('$_temelAdres/api/yemekhane-menuleri/$menuId');

    try {
      final response = await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(menu.toJson()),
          )
          .timeout(_zamanAsimi);

      return _menuCevabiniDonustur(
        response,
        'Yemekhane menüsü güncellenemedi.',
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
   * Menüyü aktif veya pasif hale getirir.
   *
   * PUT:
   * /api/yemekhane-menuleri/{menuId}/durum
   */
  Future<YemekhaneMenusu> menuDurumunuGuncelle({
    required int menuId,
    required bool aktifMi,
  }) async {
    if (menuId <= 0) {
      throw Exception('Geçersiz menü kimliği.');
    }

    final uri = Uri.parse('$_temelAdres/api/yemekhane-menuleri/$menuId/durum');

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

      return _menuCevabiniDonustur(
        response,
        'Yemekhane menüsü durumu güncellenemedi.',
      );
    } on TimeoutException {
      throw Exception('Sunucu yanıt vermedi. Lütfen tekrar deneyin.');
    } on FormatException {
      throw Exception('Sunucudan geçersiz bir yanıt geldi.');
    } on http.ClientException catch (hata) {
      throw Exception('Sunucuya bağlanılamadı: ${hata.message}');
    }
  }

  YemekhaneMenusu _menuCevabiniDonustur(
    http.Response response,
    String varsayilanHataMesaji,
  ) {
    final responseBody = utf8.decode(response.bodyBytes);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(responseBody);

      if (json is! Map<String, dynamic>) {
        throw Exception('Yemekhane menüsü geçersiz formatta geldi.');
      }

      return YemekhaneMenusu.fromJson(json);
    }

    throw Exception(_hataMesajiniAl(responseBody, varsayilanHataMesaji));
  }

  String _apiTarihFormati(DateTime tarih) {
    final yil = tarih.year.toString();
    final ay = tarih.month.toString().padLeft(2, '0');
    final gun = tarih.day.toString().padLeft(2, '0');

    return '$yil-$ay-$gun';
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
      // Yanıt JSON değilse varsayılan mesaj kullanılır.
    }

    return varsayilanMesaj;
  }
}
