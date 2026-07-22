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

  double genelNotOrtalamasi = 0;
  int toplamKredi = 0;

  bool acilanDerslerYukleniyor = false;
  String? acilanDerslerHatasi;

  String get ogrenciAd => ogrenciProfil?.adSoyad ?? '';
  String get ogrenciNo => ogrenciProfil?.ogrenciNo ?? '';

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
      final kayitliOgrenciNo = await _oturumService.ogrenciNoGetir();

      if (kayitliOgrenciNo == null || kayitliOgrenciNo.isEmpty) {
        throw Exception(
          'Oturumda öğrenci numarası bulunamadı. '
          'Tekrar giriş yap.',
        );
      }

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

      tumDonemler = notlarSonucu.donemler;
      genelNotOrtalamasi = notlarSonucu.genelNotOrtalamasi;
      toplamKredi = notlarSonucu.toplamKredi;
    } catch (e) {
      hataMesaji = e.toString().replaceFirst('Exception: ', '');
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
      acilanDersler = await _acilanDersService.acilanDersleriGetir(
        '2026-2027 Guz',
      );
    } catch (e) {
      acilanDerslerHatasi = e.toString().replaceFirst('Exception: ', '');
    } finally {
      acilanDerslerYukleniyor = false;
      notifyListeners();
    }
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
}
