import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/anket.dart';
import '../models/donem.dart';
import '../models/duyuru.dart';
import '../models/ogrenci_profil.dart';
import '../services/ogrenci_service.dart';
import '../services/oturum_service.dart';

class ObsSaglayici extends ChangeNotifier {
  bool yukleniyorMu = false;
  String? hataMesaji;
  OgrenciProfil? ogrenciProfil;
  List<Donem> tumDonemler = [];

  String get ogrenciAd => ogrenciProfil?.adSoyad ?? '';
  String get ogrenciNo => ogrenciProfil?.ogrenciNo ?? '';

  final OgrenciService _ogrenciService = OgrenciService();
  final OturumService _oturumService = OturumService();

  List<Duyuru> duyurular = [
    Duyuru(id: "1", baslik: "Bahar Dönemi Finalleri", gonderen: "Öğrenci İşleri", tarih: "16 May", icerik: "4. Yarıyıl finalleri haftaya başlıyor.", okunduMu: false),
    Duyuru(id: "2", baslik: "Derslik Değişikliği", gonderen: "Dr. A. Veli", tarih: "15 May", icerik: "Mobil Programlama dersi Lab-1'de yapılacaktır.", okunduMu: false),
  ];

  List<Anket> anketler = [
    Anket(id: "101", dersKodu: "CENG202", dersAdi: "Mobil Programlama", hocaAdi: "Dr. A. Veli", tamamlandiMi: false),
    Anket(id: "102", dersKodu: "CENG204", dersAdi: "Veritabanı Yönetimi", hocaAdi: "Prof. M. Demir", tamamlandiMi: false),
    Anket(id: "103", dersKodu: "MATH202", dersAdi: "Ayrık Matematik", hocaAdi: "Doç. Dr. A. Yılmaz", tamamlandiMi: true),
  ];

  Future<void> apiVerileriniCek() async {
    yukleniyorMu = true;
    hataMesaji = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumService.ogrenciNoGetir();
      if (kayitliOgrenciNo == null || kayitliOgrenciNo.isEmpty) {
        throw Exception('Oturumda öğrenci numarası bulunamadı. Tekrar giriş yap.');
      }

      ogrenciProfil = await _ogrenciService.profilGetir(kayitliOgrenciNo);

      final url = Uri.parse(
        'http://10.0.2.2:8080/api/ogrenciler/$kayitliOgrenciNo/notlar',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final veri = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        tumDonemler = (veri['donemler'] as List<dynamic>? ?? [])
            .map((d) => Donem.fromJson(d as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Not bilgileri alınamadı (${response.statusCode}).');
      }
    } catch (e) {
      hataMesaji = e.toString().replaceFirst('Exception: ', '');
    } finally {
      yukleniyorMu = false;
      notifyListeners();
    }
  }

  void duyuruOkunduIsaretle() => notifyListeners();

  void anketTamamla(String anketId) {
    final indeks = anketler.indexWhere((a) => a.id == anketId);
    if (indeks != -1) {
      anketler[indeks].tamamlandiMi = true;
      notifyListeners();
    }
  }
}
