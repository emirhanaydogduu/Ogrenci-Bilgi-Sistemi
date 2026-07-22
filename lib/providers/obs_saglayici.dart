import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/anket.dart';
import '../models/donem.dart';
import '../models/duyuru.dart';

class ObsSaglayici extends ChangeNotifier {
  bool yukleniyorMu = false;
  String ogrenciAd = "";
  String ogrenciNo = "";
  List<Donem> tumDonemler = [];

  List<Duyuru> duyurular = [
    Duyuru(
      id: "1",
      baslik: "Bahar Dönemi Finalleri",
      gonderen: "Öğrenci İşleri",
      tarih: "16 May",
      icerik: "4. Yarıyıl finalleri haftaya başlıyor.",
      okunduMu: false,
    ),
    Duyuru(
      id: "2",
      baslik: "Derslik Değişikliği",
      gonderen: "Dr. A. Veli",
      tarih: "15 May",
      icerik: "Mobil Programlama dersi Lab-1'de yapılacaktır.",
      okunduMu: false,
    ),
  ];

  List<Anket> anketler = [
    Anket(
      id: "101",
      dersKodu: "CENG202",
      dersAdi: "Mobil Programlama",
      hocaAdi: "Dr. A. Veli",
      tamamlandiMi: false,
    ),
    Anket(
      id: "102",
      dersKodu: "CENG204",
      dersAdi: "Veritabanı Yönetimi",
      hocaAdi: "Prof. M. Demir",
      tamamlandiMi: false,
    ),
    Anket(
      id: "103",
      dersKodu: "MATH202",
      dersAdi: "Ayrık Matematik",
      hocaAdi: "Doç. Dr. A. Yılmaz",
      tamamlandiMi: true,
    ),
  ];

  Future<void> apiVerileriniCek() async {
    yukleniyorMu = true;
    notifyListeners();

    try {
      final url = Uri.parse('http://10.0.2.2:8080/api/ogrenci/notlar');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final veri = json.decode(utf8.decode(response.bodyBytes));

        ogrenciAd = veri['ogrenci']['ad'];
        ogrenciNo = veri['ogrenci']['no'];
        tumDonemler = (veri['donemler'] as List)
            .map((d) => Donem.fromJson(d))
            .toList();
      } else {
        print("Sunucu Hatası: ${response.statusCode}");
      }
    } catch (e) {
      print("Bağlantı Hatası: $e");
    } finally {
      yukleniyorMu = false;
      notifyListeners();
    }
  }

  void duyuruOkunduIsaretle() {
    notifyListeners();
  }

  void anketTamamla(String anketId) {
    final indeks = anketler.indexWhere((a) => a.id == anketId);
    if (indeks != -1) {
      anketler[indeks].tamamlandiMi = true;
      notifyListeners();
    }
  }
}

// ============================================================================
// 3. AÇILIŞ EKRANI (OTURUM KONTROLÜ)
// ============================================================================
