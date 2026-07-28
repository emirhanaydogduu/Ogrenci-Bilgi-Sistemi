import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/obs_saglayici.dart';
import '../core/tema_yoneticisi.dart';
import '../services/oturum_service.dart';
import 'akademik_takvim_sayfasi.dart';
import 'anketler_sayfasi.dart';
import 'belge_talebi_sayfasi.dart';
import 'danisman_bilgileri_sayfasi.dart';
import 'ders_programi_sayfasi.dart';
import 'ders_secimi_sayfasi.dart';
import 'devamsizlik_sayfasi.dart';
import 'duyurular_sayfasi.dart';
import 'harc_bilgileri_sayfasi.dart';
import 'kampus_kart_sayfasi.dart';
import 'mezuniyet_ilerleme_sayfasi.dart';
import 'mufredat_durum_sayfasi.dart';
import 'not_bilgisi_sayfasi.dart';
import 'ozluk_bilgileri_sayfasi.dart';
import 'sinav_takvimi_sayfasi.dart';
import 'staj_islemleri_sayfasi.dart';
import 'transkript_sayfasi.dart';
import 'transkript_senaryosu_sayfasi.dart';

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});
  @override
  State<AnaEkran> createState() => _AnaEkranDurumu();
}

class _AnaEkranDurumu extends State<AnaEkran> {
  int _secilenSayfa = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ObsSaglayici>().apiVerileriniCek();
    });
  }

  Future<void> _cikisYap() async {
    await OturumService().oturumuKapat();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/giris', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        if (saglayici.yukleniyorMu) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (saglayici.hataMesaji != null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 56),
                    const SizedBox(height: 16),
                    Text(saglayici.hataMesaji!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: saglayici.apiVerileriniCek,
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final profil = saglayici.ogrenciProfil;
        if (profil == null) {
          return const Scaffold(
            body: Center(child: Text('Öğrenci profili bulunamadı.')),
          );
        }

        int okunmamisBildirimSayisi = saglayici.duyurular
            .where((d) => !d.okunduMu)
            .length;
        final karanlikModMu = Theme.of(context).brightness == Brightness.dark;
        final aktifDonem = saglayici.aktifDonem;

        final List<Widget> sayfalar = [
          OzlukBilgileriSayfasi(profil: profil), // 0
          saglayici.danisman == null
              ? const Center(child: Text('Danışman bilgisi bulunamadı.'))
              : DanismanBilgileriSayfasi(danisman: saglayici.danisman!), // 1
          const DersSecimiSayfasi(),
          NotBilgisiSayfasi(
            tumDonemler: saglayici.tumDonemler,
            ogrenciAd: saglayici.ogrenciAd,
            ogrenciNo: saglayici.ogrenciNo,
          ), // 3
          TranskriptSayfasi(
            tumDonemler: saglayici.tumDonemler,
            genelNotOrtalamasi: saglayici.genelNotOrtalamasi,
            toplamKredi: saglayici.toplamKredi,
          ), // 4
          aktifDonem == null
              ? const Center(
                  child: Text('Aktif dönem bulunmadığı için senaryo hesaplanamıyor.'),
                )
              : TranskriptSenaryosuSayfasi(
                  aktifDonem: aktifDonem,
                  mevcutGno: saglayici.tamamlanmisDonemlerGno,
                  tamamlananKredi: saglayici.tamamlananKredi,
                ), // 5
          const MufredatDurumSayfasi(), // 6
          DevamsizlikSayfasi(devamsizliklar: saglayici.devamsizliklar), // 7
          const MezuniyetIlerlemeSayfasi(), // 8
          const AnketlerSayfasi(), // 9
          DersProgramiSayfasi(dersler: saglayici.dersProgramlari), // 10
          SinavTakvimiSayfasi(sinavlar: saglayici.sinavlar), // 11
          AkademikTakvimSayfasi(takvim: saglayici.akademikTakvim),
          const StajIslemleriSayfasi(), // 13
          const HarcBilgileriSayfasi(), // 14
          const BelgeTalebiSayfasi(), // 15
          KampusKartSayfasi(
            ogrenciAd: saglayici.ogrenciAd,
            ogrenciNo: saglayici.ogrenciNo,
          ), // 16
          DuyurularSayfasi(
            duyurular: saglayici.duyurular,
            okunduIsaretle: saglayici.duyuruOkunduIsaretle,
          ), // 17
        ];

        final List<String> sayfaBasliklari = [
          "Özlük Bilgileri",
          "Danışman Bilgileri",
          "Ders Kayıt",
          "Not Listesi",
          "Transkript",
          "Transkript Senaryosu",
          "Müfredat Durumu",
          "Devamsızlık Durumu",
          "Mezuniyet İlerleme",
          "Değerlendirme Anketleri",
          "Ders Programı",
          "Sınav Takvimi",
          "Akademik Takvim",
          "Staj İşlemleri",
          "Harç Bilgileri",
          "Diğer Belgeler",
          "Kampüs Kart",
          "Genel Duyurular",
        ];

        bool dersMenusuAcikMi = [
          2,
          3,
          4,
          5,
          6,
          7,
          8,
          9,
        ].contains(_secilenSayfa);
        bool genelMenusuAcikMi = [
          10,
          11,
          12,
          13,
          16,
          17,
        ].contains(_secilenSayfa);
        bool finansMenusuAcikMi = [14, 15].contains(_secilenSayfa);

        return Scaffold(
          appBar: AppBar(
            title: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                sayfaBasliklari[_secilenSayfa],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            foregroundColor: karanlikModMu ? Colors.white : Colors.black87,
            elevation: 0,
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(
                  karanlikModMu ? Icons.light_mode : Icons.dark_mode,
                  color: karanlikModMu
                      ? Colors.amberAccent
                      : const Color(0xFF0284C7),
                ),
                onPressed: () {
                  temaYoneticisi.value = karanlikModMu
                      ? ThemeMode.light
                      : ThemeMode.dark;
                },
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () => setState(() => _secilenSayfa = 17),
                  ),
                  if (okunmamisBildirimSayisi > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "$okunmamisBildirimSayisi",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          drawer: Drawer(
            backgroundColor: Theme.of(context).cardColor,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UserAccountsDrawerHeader(
                  decoration: BoxDecoration(
                    color: karanlikModMu
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF0284C7),
                  ),
                  accountName: Text(
                    saglayici.ogrenciAd,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  accountEmail: Text(
                    "No: ${saglayici.ogrenciNo}\nBilgisayar Mühendisliği",
                    style: TextStyle(
                      color: karanlikModMu
                          ? const Color(0xFF38BDF8)
                          : Colors.white70,
                    ),
                  ),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: karanlikModMu
                        ? const Color(0xFF38BDF8)
                        : Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: karanlikModMu
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF0284C7),
                    ),
                  ),
                ),
                _cekmecedenElemanOlustur(
                  Icons.person_outline,
                  "Özlük Bilgileri",
                  0,
                  karanlikModMu,
                  altOgeMi: false,
                ),
                _cekmecedenElemanOlustur(
                  Icons.supervised_user_circle_outlined,
                  "Danışman Bilgileri",
                  1,
                  karanlikModMu,
                  altOgeMi: false,
                ),
                const Divider(),
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: dersMenusuAcikMi,
                    iconColor: Theme.of(context).colorScheme.primary,
                    title: Text(
                      "Ders ve Dönem İşlemleri",
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    children: [
                      _cekmecedenElemanOlustur(
                        Icons.app_registration,
                        "Ders Kayıt",
                        2,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.assessment_outlined,
                        "Not Listesi",
                        3,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.timeline,
                        "Transkript",
                        4,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.science_outlined,
                        "Transkript Senaryosu",
                        5,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.schema_outlined,
                        "Müfredat Durum",
                        6,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.rule_outlined,
                        "Devamsızlık Durumu",
                        7,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.grade_outlined,
                        "Mezuniyet İlerleme",
                        8,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.how_to_vote_outlined,
                        "Anketler",
                        9,
                        karanlikModMu,
                      ),
                    ],
                  ),
                ),
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: genelMenusuAcikMi,
                    iconColor: Theme.of(context).colorScheme.primary,
                    title: Text(
                      "Genel İşlemler",
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    children: [
                      _cekmecedenElemanOlustur(
                        Icons.calendar_today_outlined,
                        "Ders Programı",
                        10,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.timer_outlined,
                        "Sınav Takvimi",
                        11,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.date_range,
                        "Akademik Takvim",
                        12,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.work_outline,
                        "Staj İşlemleri",
                        13,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.credit_card,
                        "Kampüs Kart",
                        16,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.campaign_outlined,
                        "Genel Duyurular",
                        17,
                        karanlikModMu,
                        rozetSayisi: okunmamisBildirimSayisi,
                      ),
                    ],
                  ),
                ),
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: finansMenusuAcikMi,
                    iconColor: Theme.of(context).colorScheme.primary,
                    title: Text(
                      "Finans ve Belge İşlemleri",
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    children: [
                      _cekmecedenElemanOlustur(
                        Icons.payments_outlined,
                        "Harç Bilgileri",
                        14,
                        karanlikModMu,
                      ),
                      _cekmecedenElemanOlustur(
                        Icons.description_outlined,
                        "Diğer Belgeler",
                        15,
                        karanlikModMu,
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text(
                    "Güvenli Çıkış",
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: _cikisYap,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          body: sayfalar[_secilenSayfa],
        );
      },
    );
  }

  Widget _cekmecedenElemanOlustur(
    IconData ikon,
    String baslik,
    int indeks,
    bool karanlikModMu, {
    int rozetSayisi = 0,
    bool altOgeMi = true,
  }) {
    bool secildiMi = _secilenSayfa == indeks;
    return ListTile(
      contentPadding: EdgeInsets.only(
        left: altOgeMi ? 32.0 : 16.0,
        right: 16.0,
      ),
      leading: Icon(
        ikon,
        color: secildiMi
            ? Theme.of(context).colorScheme.primary
            : (karanlikModMu ? Colors.grey[400] : Colors.grey[700]),
      ),
      title: Text(
        baslik,
        style: TextStyle(
          color: secildiMi
              ? Theme.of(context).colorScheme.primary
              : (karanlikModMu ? Colors.grey[300] : Colors.grey[800]),
          fontWeight: secildiMi ? FontWeight.bold : FontWeight.normal,
          fontSize: 14,
        ),
      ),
      trailing: rozetSayisi > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "$rozetSayisi Yeni",
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            )
          : null,
      selected: secildiMi,
      selectedTileColor: Theme.of(
        context,
      ).colorScheme.primary.withValues(alpha: 0.1),
      onTap: () {
        setState(() => _secilenSayfa = indeks);
        Navigator.pop(context);
      },
    );
  }
}
