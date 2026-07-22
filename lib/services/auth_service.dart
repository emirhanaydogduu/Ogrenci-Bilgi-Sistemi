import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/giris_cevabi.dart';

class AuthService {
  static const String _girisAdresi =
      'http://10.0.2.2:8080/api/auth/giris';

  Future<GirisCevabi> girisYap({
    required String ogrenciNo,
    required String sifre,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(_girisAdresi),
            headers: const {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'ogrenciNo': ogrenciNo.trim(),
              'sifre': sifre,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final Map<String, dynamic> veri = _cevabiCoz(response.bodyBytes);
      final cevap = GirisCevabi.fromJson(veri);

      if (response.statusCode == 200 && cevap.basarili) {
        return cevap;
      }

      return GirisCevabi.basarisiz(
        cevap.mesaj.isNotEmpty
            ? cevap.mesaj
            : 'Öğrenci numarası veya şifre hatalı.',
      );
    } on TimeoutException {
      return GirisCevabi.basarisiz(
        'Sunucu zaman aşımına uğradı. Spring Boot çalışıyor mu?',
      );
    } on http.ClientException {
      return GirisCevabi.basarisiz(
        'Sunucuya bağlanılamadı. Spring Boot çalışıyor mu?',
      );
    } catch (hata) {
      return GirisCevabi.basarisiz('Beklenmeyen bir hata oluştu: $hata');
    }
  }

  Map<String, dynamic> _cevabiCoz(List<int> bodyBytes) {
    if (bodyBytes.isEmpty) {
      return const {
        'basarili': false,
        'mesaj': 'Sunucudan boş cevap geldi.',
      };
    }

    try {
      final decoded = jsonDecode(utf8.decode(bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      // Aşağıdaki standart hata mesajına düşer.
    }

    return const {
      'basarili': false,
      'mesaj': 'Sunucu cevabı okunamadı.',
    };
  }
}
