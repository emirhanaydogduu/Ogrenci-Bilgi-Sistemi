import 'package:flutter/foundation.dart';

import '../models/anket.dart';
import '../models/donem.dart';
import '../models/danisman.dart';
import '../models/duyuru.dart';
import '../models/ogrenci_profil.dart';
import '../models/ders_programi.dart';
import '../models/sinav.dart';
import '../models/devamsizlik.dart';
import '../models/akademik_takvim.dart';
import '../models/secilebilir_ders.dart';
import '../models/ogrenci_ders_secimi.dart';

import '../services/ogrenci_service.dart';
import '../services/danisman_service.dart';
import '../services/duyuru_service.dart';
import '../services/oturum_service.dart';
import '../services/not_service.dart';
import '../services/ders_programi_service.dart';
import '../services/sinav_service.dart';
import '../services/devamsizlik_service.dart';
import '../services/akademik_takvim_service.dart';
import '../services/acilan_ders_service.dart';
import '../services/ogrenci_ders_secimi_service.dart';

class ObsSaglayici extends ChangeNotifier {
  bool yukleniyorMu = false;
  String? hataMesaji;

  OgrenciProfil? ogrenciProfil;
  Danisman? danisman;

  List<Donem> tumDonemler = [];
  List<Duyuru> duyurular = [];
  List<DersProgrami> dersProgramlari = [];
  List<Sinav> sinavlar = [];
  List<Devamsizlik> devamsizliklar = [];
  List<AkademikTakvim> akademikTakvim = [];
  List<SecilebilirDers> acilanDersler = [];

  // Öğrencinin veritabanındaki ders seçimleri.
  List<OgrenciDersSecimi> ogrenciDersSecimleri = [];

  double genelNotOrtalamasi = 0;
  int toplamKredi = 0;

  bool acilanDerslerYukleniyor = false;
  String? acilanDerslerHatasi;

  bool dersSecimiIslemdeMi = false;
  String? dersSecimiIslemHatasi;

  String get ogrenciAd {
    return ogrenciProfil?.adSoyad ?? '';
  }

  String get ogrenciNo {
    return ogrenciProfil?.ogrenciNo ?? '';
  }

  // Danışmana gönderildikten sonra checkbox değiştirilemez.
  bool get dersSecimiKilitliMi {
    return ogrenciDersSecimleri.any((secim) => !secim.taslakMi);
  }

  String get dersSecimiDurumu {
    if (ogrenciDersSecimleri.isEmpty) {
      return 'Secim Bekleniyor';
    }

    if (ogrenciDersSecimleri.any((secim) => secim.reddedildiMi)) {
      return 'Reddedildi';
    }

    if (ogrenciDersSecimleri.every((secim) => secim.onaylandiMi)) {
      return 'Onaylandi';
    }

    if (ogrenciDersSecimleri.any((secim) => secim.danismanOnayindaMi)) {
      return 'Danisman Onayinda';
    }

    return 'Taslak';
  }

  final OgrenciService _ogrenciService = OgrenciService();

  final DanismanService _danismanService = DanismanService();

  final DuyuruService _duyuruService = DuyuruService();

  final OturumService _oturumService = OturumService();

  final NotService _notService = NotService();

  final DersProgramiService _dersProgramiService = DersProgramiService();

  final SinavService _sinavService = SinavService();

  final DevamsizlikService _devamsizlikService = DevamsizlikService();

  final AkademikTakvimService _akademikTakvimService = AkademikTakvimService();

  final AcilanDersService _acilanDersService = AcilanDersService();

  final OgrenciDersSecimiService _ogrenciDersSecimiService =
      OgrenciDersSecimiService();

  List<Anket> anketler = [
    Anket(
      id: '101',
      dersKodu: 'CENG202',
      dersAdi: 'Mobil Programlama',
      hocaAdi: 'Dr. A. Veli',
      tamamlandiMi: false,
    ),
    Anket(
      id: '102',
      dersKodu: 'CENG204',
      dersAdi: 'Veritabanı Yönetimi',
      hocaAdi: 'Prof. M. Demir',
      tamamlandiMi: false,
    ),
    Anket(
      id: '103',
      dersKodu: 'MATH202',
      dersAdi: 'Ayrık Matematik',
      hocaAdi: 'Doç. Dr. A. Yılmaz',
      tamamlandiMi: true,
    ),
  ];

  Future<void> apiVerileriniCek() async {
    yukleniyorMu = true;
    hataMesaji = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      ogrenciProfil = await _ogrenciService.profilGetir(kayitliOgrenciNo);

      danisman = await _danismanService.danismanGetir(kayitliOgrenciNo);

      duyurular = await _duyuruService.duyurulariGetir(kayitliOgrenciNo);

      final notlarSonucu = await _notService.notlariGetir(kayitliOgrenciNo);

      dersProgramlari = await _dersProgramiService.dersPrograminiGetir(
        kayitliOgrenciNo,
      );

      sinavlar = await _sinavService.sinavlariGetir(kayitliOgrenciNo);

      devamsizliklar = await _devamsizlikService.devamsizliklariGetir(
        kayitliOgrenciNo,
      );

      akademikTakvim = await _akademikTakvimService.akademikTakvimiGetir();

      acilanDersler = await _acilanDersService.acilanDersleriGetir(
        '2026-2027 Guz',
      );

      // Veritabanındaki seçimleri getirir ve
      // ilgili derslerin checkbox'ını işaretler.
      await _dersSecimleriniYukle(kayitliOgrenciNo);

      tumDonemler = notlarSonucu.donemler;

      genelNotOrtalamasi = notlarSonucu.genelNotOrtalamasi;

      toplamKredi = notlarSonucu.toplamKredi;
    } catch (e) {
      hataMesaji = _hataMesajiniTemizle(e);
    } finally {
      yukleniyorMu = false;
      notifyListeners();
    }
  }

  Future<void> acilanDersleriYukle() async {
    acilanDerslerYukleniyor = true;
    acilanDerslerHatasi = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      acilanDersler = await _acilanDersService.acilanDersleriGetir(
        '2026-2027 Guz',
      );

      await _dersSecimleriniYukle(kayitliOgrenciNo);
    } catch (e) {
      acilanDerslerHatasi = _hataMesajiniTemizle(e);
    } finally {
      acilanDerslerYukleniyor = false;
      notifyListeners();
    }
  }

  Future<void> dersSeciminiDegistir({
    required SecilebilirDers ders,
    required bool secilecekMi,
  }) async {
    if (dersSecimiIslemdeMi) {
      return;
    }

    if (dersSecimiKilitliMi) {
      throw Exception(
        'Danisman onayina gonderilen '
        'ders secimleri degistirilemez.',
      );
    }

    dersSecimiIslemdeMi = true;
    dersSecimiIslemHatasi = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      if (secilecekMi) {
        final yeniSecim = await _ogrenciDersSecimiService.dersSec(
          ogrenciNo: kayitliOgrenciNo,
          dersId: ders.id,
        );

        ogrenciDersSecimleri.removeWhere((secim) => secim.dersId == ders.id);

        ogrenciDersSecimleri.add(yeniSecim);

        ders.secildiMi = true;
      } else {
        await _ogrenciDersSecimiService.dersSeciminiKaldir(
          ogrenciNo: kayitliOgrenciNo,
          dersId: ders.id,
        );

        ogrenciDersSecimleri.removeWhere((secim) => secim.dersId == ders.id);

        ders.secildiMi = false;
      }
    } catch (e) {
      dersSecimiIslemHatasi = _hataMesajiniTemizle(e);

      rethrow;
    } finally {
      dersSecimiIslemdeMi = false;
      notifyListeners();
    }
  }

  Future<void> dersSecimleriniDanismanaGonder() async {
    if (dersSecimiIslemdeMi) {
      return;
    }

    if (ogrenciDersSecimleri.isEmpty) {
      throw Exception(
        'Danismana gonderilecek '
        'ders secimi bulunamadi.',
      );
    }

    if (dersSecimiKilitliMi) {
      throw Exception(
        'Ders secimleri zaten '
        'danisman onayina gonderildi.',
      );
    }

    dersSecimiIslemdeMi = true;
    dersSecimiIslemHatasi = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      final guncellenenSecimler = await _ogrenciDersSecimiService
          .danismanaGonder(kayitliOgrenciNo);

      for (final guncellenenSecim in guncellenenSecimler) {
        ogrenciDersSecimleri.removeWhere(
          (secim) => secim.dersId == guncellenenSecim.dersId,
        );

        ogrenciDersSecimleri.add(guncellenenSecim);
      }
    } catch (e) {
      dersSecimiIslemHatasi = _hataMesajiniTemizle(e);

      rethrow;
    } finally {
      dersSecimiIslemdeMi = false;
      notifyListeners();
    }
  }

  Future<void> _dersSecimleriniYukle(String ogrenciNo) async {
    ogrenciDersSecimleri = await _ogrenciDersSecimiService
        .ogrencininSecimleriniGetir(ogrenciNo);

    final seciliDersIdleri = ogrenciDersSecimleri
        .map((secim) => secim.dersId)
        .toSet();

    for (final ders in acilanDersler) {
      ders.secildiMi = seciliDersIdleri.contains(ders.id);
    }
  }

  Future<String> _oturumdakiOgrenciNoGetir() async {
    final kayitliOgrenciNo = await _oturumService.ogrenciNoGetir();

    if (kayitliOgrenciNo == null || kayitliOgrenciNo.trim().isEmpty) {
      throw Exception(
        'Oturumda ogrenci numarasi '
        'bulunamadi. Tekrar giris yap.',
      );
    }

    return kayitliOgrenciNo.trim();
  }

  Future<void> duyuruOkunduIsaretle(int duyuruId) async {
    final kayitliOgrenciNo = await _oturumService.ogrenciNoGetir();

    if (kayitliOgrenciNo == null || kayitliOgrenciNo.isEmpty) {
      return;
    }

    final indeks = duyurular.indexWhere((duyuru) => duyuru.id == duyuruId);

    if (indeks == -1 || duyurular[indeks].okunduMu) {
      return;
    }

    await _duyuruService.okunduIsaretle(kayitliOgrenciNo, duyuruId);

    duyurular[indeks].okunduMu = true;
    notifyListeners();
  }

  void anketTamamla(String anketId) {
    final indeks = anketler.indexWhere((anket) => anket.id == anketId);

    if (indeks != -1) {
      anketler[indeks].tamamlandiMi = true;
      notifyListeners();
    }
  }

  String _hataMesajiniTemizle(Object hata) {
    return hata.toString().replaceFirst('Exception: ', '');
  }
}
