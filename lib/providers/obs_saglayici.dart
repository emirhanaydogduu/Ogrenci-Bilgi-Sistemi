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
import '../models/belge_talebi.dart';
import '../models/harc_bilgisi.dart';
import '../models/staj_basvurusu.dart';
import '../models/kampus_karti.dart';
import '../models/yemekhane_menusu.dart';
import '../models/mezuniyet_durumu.dart';
import '../models/mufredat_durumu.dart';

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
import '../services/anket_service.dart';
import '../services/belge_talebi_service.dart';
import '../services/harc_bilgisi_service.dart';
import '../services/staj_basvurusu_service.dart';
import '../services/kampus_karti_service.dart';
import '../services/yemekhane_menusu_service.dart';
import '../services/mezuniyet_durumu_service.dart';
import '../services/mufredat_service.dart';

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
  List<BelgeTalebi> belgeTalepleri = [];
  List<HarcBilgisi> harcBilgileri = [];
  List<StajBasvurusu> stajBasvurulari = [];
  KampusKarti? kampusKarti;
  YemekhaneMenusu? bugununYemekhaneMenusu;
  MezuniyetDurumu? mezuniyetDurumu;
  MufredatDurumu? mufredatDurumu;

  // Öğrencinin veritabanındaki ders seçimleri.
  List<OgrenciDersSecimi> ogrenciDersSecimleri = [];

  double genelNotOrtalamasi = 0;
  int toplamKredi = 0;

  Donem? get aktifDonem {
    for (final donem in tumDonemler.reversed) {
      if (donem.aktifMi) return donem;
    }
    return null;
  }

  int get tamamlananKredi {
    return tumDonemler
        .where((donem) => !donem.aktifMi)
        .fold(0, (toplam, donem) => toplam + donem.toplamKredi);
  }

  double get tamamlanmisDonemlerGno {
    final tamamlananDonemler = tumDonemler.where(
      (donem) => !donem.aktifMi,
    );

    int krediToplami = 0;
    double puanToplami = 0;

    for (final donem in tamamlananDonemler) {
      for (final ders in donem.dersler) {
        if (ders.harfNotu == '-') continue;
        krediToplami += ders.kredi;
        puanToplami += ders.katsayi * ders.kredi;
      }
    }

    return krediToplami == 0 ? 0.0 : puanToplami / krediToplami;
  }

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

  final AnketService _anketService = AnketService();

  final BelgeTalebiService _belgeTalebiService = BelgeTalebiService();

  final HarcBilgisiService _harcBilgisiService = HarcBilgisiService();

  final StajBasvurusuService _stajBasvurusuService =
      StajBasvurusuService();

  final KampusKartiService _kampusKartiService =
      KampusKartiService();

  final YemekhaneMenusuService _yemekhaneMenusuService =
      YemekhaneMenusuService();

  final MezuniyetDurumuService _mezuniyetDurumuService =
      MezuniyetDurumuService();

  final MufredatService _mufredatService =
      MufredatService();

  List<Anket> anketler = [];

  bool anketlerYukleniyor = false;
  String? anketlerHatasi;

  bool anketGonderiliyorMu = false;
  String? anketGondermeHatasi;

  bool belgeTalepleriYukleniyor = false;
  String? belgeTalepleriHatasi;

  bool belgeTalebiIslemdeMi = false;
  String? belgeTalebiIslemHatasi;

  bool harcBilgileriYukleniyor = false;
  String? harcBilgileriHatasi;

  bool stajBasvurulariYukleniyor = false;
  String? stajBasvurulariHatasi;

  bool stajBasvurusuIslemdeMi = false;
  String? stajBasvurusuIslemHatasi;

  bool kampusKartiYukleniyor = false;
  String? kampusKartiHatasi;

  bool kampusKartiIslemdeMi = false;
  String? kampusKartiIslemHatasi;

  bool yemekhaneMenusuYukleniyor = false;
  String? yemekhaneMenusuHatasi;

  bool mezuniyetDurumuYukleniyor = false;
  String? mezuniyetDurumuHatasi;

  bool mufredatDurumuYukleniyor = false;
  String? mufredatDurumuHatasi;

  Future<void> apiVerileriniCek() async {
    yukleniyorMu = true;
    hataMesaji = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      ogrenciProfil = await _ogrenciService.profilGetir(kayitliOgrenciNo);

      danisman = await _danismanService.danismanGetir(kayitliOgrenciNo);

      duyurular = await _duyuruService.duyurulariGetir(kayitliOgrenciNo);

      anketler = await _anketService.anketleriGetir(kayitliOgrenciNo);

      belgeTalepleri = await _belgeTalebiService.belgeTalepleriniGetir(
        kayitliOgrenciNo,
      );

      harcBilgileri = await _harcBilgisiService.harcBilgileriniGetir(
        kayitliOgrenciNo,
      );

      stajBasvurulari =
          await _stajBasvurusuService.stajBasvurulariniGetir(
        kayitliOgrenciNo,
      );

      // Kampüs kartı veya günlük menü bulunamazsa diğer modüllerin
      // yüklenmesini engellememesi için ayrı ayrı yakalanır.
      try {
        kampusKarti = await _kampusKartiService.kampusKartiniGetir(
          kayitliOgrenciNo,
        );
        kampusKartiHatasi = null;
      } catch (hata) {
        kampusKarti = null;
        kampusKartiHatasi = _hataMesajiniTemizle(hata);
      }

      try {
        bugununYemekhaneMenusu =
            await _yemekhaneMenusuService.bugununMenusunuGetir();
        yemekhaneMenusuHatasi = null;
      } catch (hata) {
        bugununYemekhaneMenusu = null;
        yemekhaneMenusuHatasi = _hataMesajiniTemizle(hata);
      }

      // Mezuniyet ilerlemesi not, ders ve staj verilerinden
      // backend tarafından anlık hesaplanır.
      try {
        mezuniyetDurumu =
            await _mezuniyetDurumuService.mezuniyetDurumunuGetir(
          kayitliOgrenciNo,
        );
        mezuniyetDurumuHatasi = null;
      } catch (hata) {
        mezuniyetDurumu = null;
        mezuniyetDurumuHatasi = _hataMesajiniTemizle(hata);
      }

      // Müfredat ekranı öğrencinin notlarıyla eşleştirilmiş
      // tam ders planını backend'den alır.
      try {
        mufredatDurumu =
            await _mufredatService.mufredatDurumunuGetir(
          kayitliOgrenciNo,
        );
        mufredatDurumuHatasi = null;
      } catch (hata) {
        mufredatDurumu = null;
        mufredatDurumuHatasi = _hataMesajiniTemizle(hata);
      }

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

  Future<void> anketleriYukle() async {
    anketlerYukleniyor = true;
    anketlerHatasi = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      anketler = await _anketService.anketleriGetir(kayitliOgrenciNo);
    } catch (hata) {
      anketlerHatasi = _hataMesajiniTemizle(hata);
    } finally {
      anketlerYukleniyor = false;
      notifyListeners();
    }
  }

  Future<void> anketTamamla({
    required int anketId,
    required int dersPuani,
    required int hocaPuani,
    String? gorus,
  }) async {
    if (anketGonderiliyorMu) {
      return;
    }

    anketGonderiliyorMu = true;
    anketGondermeHatasi = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      await _anketService.anketiTamamla(
        ogrenciNo: kayitliOgrenciNo,
        anketId: anketId,
        dersPuani: dersPuani,
        hocaPuani: hocaPuani,
        gorus: gorus,
      );

      final int indeks = anketler.indexWhere((anket) => anket.id == anketId);

      if (indeks != -1) {
        anketler[indeks].tamamlandiMi = true;
      }
    } catch (hata) {
      anketGondermeHatasi = _hataMesajiniTemizle(hata);

      rethrow;
    } finally {
      anketGonderiliyorMu = false;
      notifyListeners();
    }
  }

  String _hataMesajiniTemizle(Object hata) {
    return hata.toString().replaceFirst('Exception: ', '');
  }

  Future<void> belgeTalepleriniYukle() async {
    belgeTalepleriYukleniyor = true;
    belgeTalepleriHatasi = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      belgeTalepleri = await _belgeTalebiService.belgeTalepleriniGetir(
        kayitliOgrenciNo,
      );
    } catch (hata) {
      belgeTalepleriHatasi = _hataMesajiniTemizle(hata);
    } finally {
      belgeTalepleriYukleniyor = false;
      notifyListeners();
    }
  }

  Future<void> belgeTalebiOlustur({
    required String belgeTuru,
    String? aciklama,
  }) async {
    if (belgeTalebiIslemdeMi) {
      return;
    }

    belgeTalebiIslemdeMi = true;
    belgeTalebiIslemHatasi = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      final yeniTalep = await _belgeTalebiService.belgeTalebiOlustur(
        ogrenciNo: kayitliOgrenciNo,
        belgeTuru: belgeTuru,
        aciklama: aciklama,
      );

      // Talepler en yeniden eskiye gösterildiği
      // için yeni kaydı listenin başına ekliyoruz.
      belgeTalepleri.insert(0, yeniTalep);
    } catch (hata) {
      belgeTalebiIslemHatasi = _hataMesajiniTemizle(hata);

      rethrow;
    } finally {
      belgeTalebiIslemdeMi = false;
      notifyListeners();
    }
  }

  Future<void> belgeTalebiniIptalEt(int talepId) async {
    if (belgeTalebiIslemdeMi) {
      return;
    }

    belgeTalebiIslemdeMi = true;
    belgeTalebiIslemHatasi = null;
    notifyListeners();

    try {
      final kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      final guncellenenTalep = await _belgeTalebiService.belgeTalebiniIptalEt(
        ogrenciNo: kayitliOgrenciNo,
        talepId: talepId,
      );

      final indeks = belgeTalepleri.indexWhere((talep) => talep.id == talepId);

      if (indeks != -1) {
        belgeTalepleri[indeks] = guncellenenTalep;
      }
    } catch (hata) {
      belgeTalebiIslemHatasi = _hataMesajiniTemizle(hata);

      rethrow;
    } finally {
      belgeTalebiIslemdeMi = false;
      notifyListeners();
    }
  }

  bool bekleyenBelgeTalebiVarMi(String belgeTuru) {
    return belgeTalepleri.any(
      (talep) => talep.belgeTuru == belgeTuru && talep.bekliyorMu,
    );
  }

  Future<void> harcBilgileriniYukle() async {
    harcBilgileriYukleniyor = true;
    harcBilgileriHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo = await _oturumdakiOgrenciNoGetir();

      harcBilgileri = await _harcBilgisiService.harcBilgileriniGetir(
        kayitliOgrenciNo,
      );
    } catch (hata) {
      harcBilgileriHatasi = _hataMesajiniTemizle(hata);
    } finally {
      harcBilgileriYukleniyor = false;
      notifyListeners();
    }
  }

  Future<void> stajBasvurulariniYukle() async {
    stajBasvurulariYukleniyor = true;
    stajBasvurulariHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo =
          await _oturumdakiOgrenciNoGetir();

      stajBasvurulari =
          await _stajBasvurusuService.stajBasvurulariniGetir(
        kayitliOgrenciNo,
      );
    } catch (hata) {
      stajBasvurulariHatasi =
          _hataMesajiniTemizle(hata);
    } finally {
      stajBasvurulariYukleniyor = false;
      notifyListeners();
    }
  }

  Future<void> stajBasvurusuOlustur({
    required String stajTuru,
    required String kurumAdi,
    required DateTime baslangicTarihi,
    required DateTime bitisTarihi,
    required int isGunu,
    String? aciklama,
  }) async {
    if (stajBasvurusuIslemdeMi) {
      return;
    }

    stajBasvurusuIslemdeMi = true;
    stajBasvurusuIslemHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo =
          await _oturumdakiOgrenciNoGetir();

      final StajBasvurusu yeniBasvuru =
          await _stajBasvurusuService.stajBasvurusuOlustur(
        ogrenciNo: kayitliOgrenciNo,
        stajTuru: stajTuru,
        kurumAdi: kurumAdi,
        baslangicTarihi: baslangicTarihi,
        bitisTarihi: bitisTarihi,
        isGunu: isGunu,
        aciklama: aciklama,
      );

      stajBasvurulari.insert(0, yeniBasvuru);
    } catch (hata) {
      stajBasvurusuIslemHatasi =
          _hataMesajiniTemizle(hata);

      rethrow;
    } finally {
      stajBasvurusuIslemdeMi = false;
      notifyListeners();
    }
  }

  Future<void> stajBasvurusunuIptalEt(
    int basvuruId,
  ) async {
    if (stajBasvurusuIslemdeMi) {
      return;
    }

    stajBasvurusuIslemdeMi = true;
    stajBasvurusuIslemHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo =
          await _oturumdakiOgrenciNoGetir();

      final StajBasvurusu guncellenenBasvuru =
          await _stajBasvurusuService.stajBasvurusunuIptalEt(
        ogrenciNo: kayitliOgrenciNo,
        basvuruId: basvuruId,
      );

      final int indeks = stajBasvurulari.indexWhere(
        (StajBasvurusu basvuru) =>
            basvuru.id == basvuruId,
      );

      if (indeks != -1) {
        stajBasvurulari[indeks] =
            guncellenenBasvuru;
      }
    } catch (hata) {
      stajBasvurusuIslemHatasi =
          _hataMesajiniTemizle(hata);

      rethrow;
    } finally {
      stajBasvurusuIslemdeMi = false;
      notifyListeners();
    }
  }

  bool bekleyenStajBasvurusuVarMi(
    String stajTuru,
  ) {
    return stajBasvurulari.any(
      (StajBasvurusu basvuru) =>
          basvuru.stajTuru == stajTuru &&
          basvuru.bekliyorMu,
    );
  }


  Future<void> kampusKartiniYukle() async {
    kampusKartiYukleniyor = true;
    kampusKartiHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo =
          await _oturumdakiOgrenciNoGetir();

      kampusKarti = await _kampusKartiService.kampusKartiniGetir(
        kayitliOgrenciNo,
      );
    } catch (hata) {
      kampusKarti = null;
      kampusKartiHatasi = _hataMesajiniTemizle(hata);
    } finally {
      kampusKartiYukleniyor = false;
      notifyListeners();
    }
  }

  Future<void> kampusKartinaBakiyeYukle(
    double tutar,
  ) async {
    if (kampusKartiIslemdeMi) {
      return;
    }

    kampusKartiIslemdeMi = true;
    kampusKartiIslemHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo =
          await _oturumdakiOgrenciNoGetir();

      kampusKarti = await _kampusKartiService.bakiyeYukle(
        ogrenciNo: kayitliOgrenciNo,
        tutar: tutar,
      );
    } catch (hata) {
      kampusKartiIslemHatasi = _hataMesajiniTemizle(hata);
      rethrow;
    } finally {
      kampusKartiIslemdeMi = false;
      notifyListeners();
    }
  }

  Future<void> kampusKartiDurumunuGuncelle(
    bool aktifMi,
  ) async {
    if (kampusKartiIslemdeMi) {
      return;
    }

    kampusKartiIslemdeMi = true;
    kampusKartiIslemHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo =
          await _oturumdakiOgrenciNoGetir();

      kampusKarti = await _kampusKartiService.kartDurumunuGuncelle(
        ogrenciNo: kayitliOgrenciNo,
        aktifMi: aktifMi,
      );
    } catch (hata) {
      kampusKartiIslemHatasi = _hataMesajiniTemizle(hata);
      rethrow;
    } finally {
      kampusKartiIslemdeMi = false;
      notifyListeners();
    }
  }

  Future<void> bugununYemekhaneMenusunuYukle() async {
    yemekhaneMenusuYukleniyor = true;
    yemekhaneMenusuHatasi = null;
    notifyListeners();

    try {
      bugununYemekhaneMenusu =
          await _yemekhaneMenusuService.bugununMenusunuGetir();
    } catch (hata) {
      bugununYemekhaneMenusu = null;
      yemekhaneMenusuHatasi = _hataMesajiniTemizle(hata);
    } finally {
      yemekhaneMenusuYukleniyor = false;
      notifyListeners();
    }
  }

  Future<void> yemekhaneMenusunuTariheGoreYukle(
    DateTime tarih,
  ) async {
    yemekhaneMenusuYukleniyor = true;
    yemekhaneMenusuHatasi = null;
    notifyListeners();

    try {
      bugununYemekhaneMenusu =
          await _yemekhaneMenusuService.tariheGoreMenuGetir(
        tarih,
      );
    } catch (hata) {
      bugununYemekhaneMenusu = null;
      yemekhaneMenusuHatasi = _hataMesajiniTemizle(hata);
    } finally {
      yemekhaneMenusuYukleniyor = false;
      notifyListeners();
    }
  }


  Future<void> mezuniyetDurumunuYukle() async {
    mezuniyetDurumuYukleniyor = true;
    mezuniyetDurumuHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo =
          await _oturumdakiOgrenciNoGetir();

      mezuniyetDurumu =
          await _mezuniyetDurumuService.mezuniyetDurumunuGetir(
        kayitliOgrenciNo,
      );
    } catch (hata) {
      mezuniyetDurumu = null;
      mezuniyetDurumuHatasi =
          _hataMesajiniTemizle(hata);
    } finally {
      mezuniyetDurumuYukleniyor = false;
      notifyListeners();
    }
  }

  Future<void> mufredatDurumunuYukle() async {
    mufredatDurumuYukleniyor = true;
    mufredatDurumuHatasi = null;
    notifyListeners();

    try {
      final String kayitliOgrenciNo =
          await _oturumdakiOgrenciNoGetir();

      mufredatDurumu =
          await _mufredatService.mufredatDurumunuGetir(
        kayitliOgrenciNo,
      );

      // Müfredat değiştiğinde mezuniyet AKTS hesabını da yeniler.
      try {
        mezuniyetDurumu =
            await _mezuniyetDurumuService.mezuniyetDurumunuGetir(
          kayitliOgrenciNo,
        );
        mezuniyetDurumuHatasi = null;
      } catch (hata) {
        mezuniyetDurumuHatasi =
            _hataMesajiniTemizle(hata);
      }
    } catch (hata) {
      mufredatDurumu = null;
      mufredatDurumuHatasi =
          _hataMesajiniTemizle(hata);
    } finally {
      mufredatDurumuYukleniyor = false;
      notifyListeners();
    }
  }


}
