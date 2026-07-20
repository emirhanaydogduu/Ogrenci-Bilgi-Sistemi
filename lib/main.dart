import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- GLOBAL TEMA YÖNETİCİSİ ---
final ValueNotifier<ThemeMode> temaYoneticisi = ValueNotifier(ThemeMode.dark);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ObsSaglayici())],
      child: const ObsUygulamasi(),
    ),
  );
}

class ObsUygulamasi extends StatelessWidget {
  const ObsUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaYoneticisi,
      builder: (context, mevcutMod, child) {
        return MaterialApp(
          title: 'Kampüs OBS',
          debugShowCheckedModeBanner: false,
          themeMode: mevcutMod,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: const Color(0xFF0284C7),
            scaffoldBackgroundColor: const Color(0xFFF1F5F9),
            cardColor: Colors.white,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0284C7),
              secondary: Color(0xFF16A34A),
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: const Color(0xFF38BDF8),
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            cardColor: const Color(0xFF1E293B),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF38BDF8),
              secondary: Color(0xFF4ADE80),
            ),
          ),
          home: const AcilisEkrani(),
        );
      },
    );
  }
}

// ============================================================================
// 1. JSON MODELLERİ (VERİ TABANI MİMARİSİ)
// ============================================================================

class Ders {
  String kod;
  String ad;
  int kredi;
  double vize;
  double finalNotu;
  String? harfKesen;
  Ders({
    required this.kod,
    required this.ad,
    required this.kredi,
    required this.vize,
    required this.finalNotu,
    this.harfKesen,
  });

  factory Ders.fromJson(Map<String, dynamic> json) {
    return Ders(
      kod: json['kod'],
      ad: json['ad'],
      kredi: json['kredi'],
      vize: (json['vize'] as num).toDouble(),
      finalNotu: (json['finalNotu'] as num).toDouble(),
      harfKesen: json['harfKesen'],
    );
  }

  double get ortalama => (vize * 0.4) + (finalNotu * 0.6);
  String get harfNotu {
    if (harfKesen != null) return harfKesen!;
    if (vize == 0 && finalNotu == 0) return '-';
    double ort = ortalama;
    if (ort >= 90) return 'AA';
    if (ort >= 85) return 'BA';
    if (ort >= 80) return 'BB';
    if (ort >= 75) return 'CB';
    if (ort >= 65) return 'CC';
    if (ort >= 58) return 'DC';
    if (ort >= 50) return 'DD';
    if (ort >= 40) return 'FD';
    return 'FF';
  }

  double get katsayi {
    switch (harfNotu) {
      case 'AA':
        return 4.0;
      case 'BA':
        return 3.5;
      case 'BB':
        return 3.0;
      case 'CB':
        return 2.5;
      case 'CC':
        return 2.0;
      case 'DC':
        return 1.5;
      case 'DD':
        return 1.0;
      case 'FD':
        return 0.5;
      default:
        return 0.0;
    }
  }

  bool get gectiMi => harfNotu != 'FF' && harfNotu != 'FD' && harfNotu != '-';
}

class Donem {
  String ad;
  bool aktifMi;
  List<Ders> dersler;
  Donem({required this.ad, required this.aktifMi, required this.dersler});

  factory Donem.fromJson(Map<String, dynamic> json) {
    var dersListesi = json['dersler'] as List;
    return Donem(
      ad: json['ad'],
      aktifMi: json['aktifMi'],
      dersler: dersListesi.map((i) => Ders.fromJson(i)).toList(),
    );
  }

  double get donemOrtalamasi {
    if (dersler.isEmpty) return 0.0;
    double toplamPuan = 0;
    int toplamKredi = 0;
    for (var ders in dersler) {
      if (ders.harfNotu != '-') {
        toplamPuan += ders.katsayi * ders.kredi;
        toplamKredi += ders.kredi;
      }
    }
    return toplamKredi == 0 ? 0.0 : toplamPuan / toplamKredi;
  }
}

class Duyuru {
  String id;
  String baslik;
  String gonderen;
  String tarih;
  String icerik;
  bool okunduMu;
  Duyuru({
    required this.id,
    required this.baslik,
    required this.gonderen,
    required this.tarih,
    required this.icerik,
    this.okunduMu = false,
  });
}

class SecilebilirDers {
  String kod;
  String ad;
  int akts;
  bool zorunluMu;
  String ogretimElemani;
  bool secildiMi;
  SecilebilirDers({
    required this.kod,
    required this.ad,
    required this.akts,
    required this.zorunluMu,
    required this.ogretimElemani,
    this.secildiMi = false,
  });
}

// YENİ EKLENEN MODEL: ANKET
class Anket {
  String id;
  String dersKodu;
  String dersAdi;
  String hocaAdi;
  bool tamamlandiMi;
  Anket({
    required this.id,
    required this.dersKodu,
    required this.dersAdi,
    required this.hocaAdi,
    required this.tamamlandiMi,
  });
}

// ============================================================================
// 2. PROVIDER (STATE MANAGEMENT & API SİMÜLASYONU)
// ============================================================================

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

  // YENİ EKLENEN VERİ: Anket Listesi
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
    await Future.delayed(const Duration(seconds: 1)); // API Gecikmesi
    const String sunucuYaniti = '''
    {
      "ogrenci": { "ad": "Ahmet Yılmaz", "no": "20231024050" },
      "donemler": [
        { "ad": "1. Yarıyıl (Güz)", "aktifMi": false, "dersler": [ {"kod": "CENG101", "ad": "Programlama Temelleri", "kredi": 4, "vize": 80, "finalNotu": 90, "harfKesen": "BA"}, {"kod": "MATH101", "ad": "Matematik I", "kredi": 4, "vize": 70, "finalNotu": 80, "harfKesen": "BB"}, {"kod": "PHYS101", "ad": "Fizik I", "kredi": 3, "vize": 60, "finalNotu": 65, "harfKesen": "CB"} ] },
        { "ad": "2. Yarıyıl (Bahar)", "aktifMi": false, "dersler": [ {"kod": "CENG102", "ad": "Nesne Yönelimli Programlama", "kredi": 4, "vize": 85, "finalNotu": 90, "harfKesen": "AA"}, {"kod": "MATH102", "ad": "Matematik II", "kredi": 4, "vize": 30, "finalNotu": 40, "harfKesen": "FF"}, {"kod": "MATH104", "ad": "Lineer Cebir", "kredi": 3, "vize": 75, "finalNotu": 80, "harfKesen": "BB"} ] },
        { "ad": "3. Yarıyıl (Güz)", "aktifMi": false, "dersler": [ {"kod": "CENG201", "ad": "Veri Yapıları", "kredi": 4, "vize": 90, "finalNotu": 95, "harfKesen": "AA"}, {"kod": "CENG203", "ad": "Lojik Devreler", "kredi": 3, "vize": 70, "finalNotu": 80, "harfKesen": "BB"} ] },
        { "ad": "4. Yarıyıl (Bahar)", "aktifMi": true, "dersler": [ {"kod": "CENG202", "ad": "Mobil Programlama", "kredi": 4, "vize": 85, "finalNotu": 90, "harfKesen": null}, {"kod": "CENG204", "ad": "Veritabanı Yönetimi", "kredi": 4, "vize": 65, "finalNotu": 75, "harfKesen": null}, {"kod": "MATH202", "ad": "Ayrık Matematik", "kredi": 3, "vize": 45, "finalNotu": 50, "harfKesen": null}, {"kod": "MATH102", "ad": "Matematik II (Alttan)", "kredi": 4, "vize": 70, "finalNotu": 0, "harfKesen": null} ] }
      ]
    }
    ''';
    final veri = json.decode(sunucuYaniti);
    ogrenciAd = veri['ogrenci']['ad'];
    ogrenciNo = veri['ogrenci']['no'];
    tumDonemler = (veri['donemler'] as List)
        .map((d) => Donem.fromJson(d))
        .toList();
    yukleniyorMu = false;
    notifyListeners();
  }

  void duyuruOkunduIsaretle() {
    notifyListeners();
  }

  // YENİ EKLENEN METOT: Anket Tamamlama
  void anketTamamla(String anketId) {
    final indeks = anketler.indexWhere((a) => a.id == anketId);
    if (indeks != -1) {
      anketler[indeks].tamamlandiMi = true;
      notifyListeners(); // Ekranı güncelle
    }
  }
}

// ============================================================================
// 3. AÇILIŞ EKRANI (OTURUM KONTROLÜ)
// ============================================================================

class AcilisEkrani extends StatefulWidget {
  const AcilisEkrani({super.key});
  @override
  State<AcilisEkrani> createState() => _AcilisEkraniDurumu();
}

class _AcilisEkraniDurumu extends State<AcilisEkrani> {
  @override
  void initState() {
    super.initState();
    _oturumKontroluYap();
  }

  Future<void> _oturumKontroluYap() async {
    final prefs = await SharedPreferences.getInstance();
    final bool girisYapildiMi = prefs.getBool('oturumAcik') ?? false;
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    if (girisYapildiMi) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AnaEkran()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const GirisEkrani()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school, size: 80, color: Color(0xFF38BDF8)),
            SizedBox(height: 20),
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text(
              "Sistem Başlatılıyor...",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 4. GİRİŞ EKRANI
// ============================================================================

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});
  @override
  State<GirisEkrani> createState() => _GirisEkraniDurumu();
}

class _GirisEkraniDurumu extends State<GirisEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _numaraKontrolcusu = TextEditingController(text: "20231024050");
  final _sifreKontrolcusu = TextEditingController(text: "123456");
  bool _sifreGizliMi = true;
  String _hataMesaji = "";

  Future<void> _girisYap() async {
    if (_formAnahtari.currentState!.validate()) {
      if (_numaraKontrolcusu.text == "20231024050" &&
          _sifreKontrolcusu.text == "123456") {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('oturumAcik', true);
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AnaEkran()),
        );
      } else {
        setState(() => _hataMesaji = "Hatalı öğrenci numarası veya şifre!");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final karanlikModMu = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formAnahtari,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.school,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "KAMPÜS OBS",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Öğrenci Bilgi Sistemi",
                  style: TextStyle(
                    color: karanlikModMu ? Colors.grey[400] : Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),
                if (_hataMesaji.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.redAccent),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _hataMesaji,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                  ),
                TextFormField(
                  controller: _numaraKontrolcusu,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Öğrenci Numarası",
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                  validator: (deger) => deger == null || deger.isEmpty
                      ? "Numaranızı girin"
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _sifreKontrolcusu,
                  obscureText: _sifreGizliMi,
                  decoration: InputDecoration(
                    labelText: "Şifre",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _sifreGizliMi ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () =>
                          setState(() => _sifreGizliMi = !_sifreGizliMi),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                  validator: (deger) =>
                      deger == null || deger.isEmpty ? "Şifrenizi girin" : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _girisYap,
                    child: const Text(
                      "GİRİŞ YAP",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 5. ANA EKRAN VE AKILLI ÇEKMECE
// ============================================================================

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
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('oturumAcik');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const GirisEkrani()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        if (saglayici.yukleniyorMu || saglayici.tumDonemler.isEmpty) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        int okunmamisBildirimSayisi = saglayici.duyurular
            .where((d) => !d.okunduMu)
            .length;
        final karanlikModMu = Theme.of(context).brightness == Brightness.dark;

        final List<Widget> sayfalar = [
          OzlukBilgileriSayfasi(
            ogrenciAd: saglayici.ogrenciAd,
            ogrenciNo: saglayici.ogrenciNo,
          ), // 0
          const DanismanBilgileriSayfasi(), // 1
          const DersSecimiSayfasi(), // 2
          NotBilgisiSayfasi(
            tumDonemler: saglayici.tumDonemler,
            ogrenciAd: saglayici.ogrenciAd,
            ogrenciNo: saglayici.ogrenciNo,
          ), // 3
          TranskriptSayfasi(tumDonemler: saglayici.tumDonemler), // 4
          TranskriptSenaryosuSayfasi(
            aktifDonem: saglayici.tumDonemler.lastWhere((d) => d.aktifMi),
          ), // 5
          MufredatDurumSayfasi(tumDonemler: saglayici.tumDonemler), // 6
          const DevamsizlikSayfasi(), // 7
          const MezuniyetIlerlemeSayfasi(), // 8
          const AnketlerSayfasi(), // 9 - YENİ EKLENDİ
          const DersProgramiSayfasi(), // 10
          const SinavTakvimiSayfasi(), // 11
          const AkademikTakvimSayfasi(), // 12
          const StajIslemleriSayfasi(), // 13
          const HarcBilgileriSayfasi(), // 14
          const BelgeTalebiSayfasi(), // 15
          KampusKartSayfasi(
            ogrenciAd: saglayici.ogrenciAd,
            ogrenciNo: saglayici.ogrenciNo,
          ), // 16
          DuyurularSayfasi(
            duyurular: saglayici.duyurular,
            sayfayiGuncelle: () => saglayici.duyuruOkunduIsaretle(),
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
                      ), // YENİ EKLENDİ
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
      selectedTileColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      onTap: () {
        setState(() => _secilenSayfa = indeks);
        Navigator.pop(context);
      },
    );
  }
}

// ============================================================================
// 7. EKRAN WIDGETLARI (BÜTÜN ÖZELLİKLER DAHİL)
// ============================================================================

// 0. ÖZLÜK BİLGİLERİ
class OzlukBilgileriSayfasi extends StatelessWidget {
  final String ogrenciAd;
  final String ogrenciNo;
  const OzlukBilgileriSayfasi({
    super.key,
    required this.ogrenciAd,
    required this.ogrenciNo,
  });
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Theme.of(
              context,
            ).colorScheme.primary.withOpacity(0.2),
            child: Icon(
              Icons.person,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ogrenciAd,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            ogrenciNo,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          _bilgiKartiOlustur(context, "Akademik Bilgiler", [
            _bilgiSatiriOlustur("Fakülte", "Mühendislik Fakültesi"),
            _bilgiSatiriOlustur("Bölüm", "Bilgisayar Mühendisliği"),
            _bilgiSatiriOlustur("Sınıf", "2. Sınıf"),
          ]),
          const SizedBox(height: 16),
          _bilgiKartiOlustur(context, "İletişim Bilgileri", [
            _bilgiSatiriOlustur("E-Posta", "$ogrenciNo@kampus.edu.tr"),
            _bilgiSatiriOlustur("Telefon", "+90 555 123 4567"),
          ]),
        ],
      ),
    );
  }

  Widget _bilgiKartiOlustur(
    BuildContext context,
    String baslik,
    List<Widget> elemanlar,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              baslik,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            ...elemanlar,
          ],
        ),
      ),
    );
  }

  Widget _bilgiSatiriOlustur(String etiket, String deger) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              etiket,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              deger,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// 1. DANIŞMAN BİLGİLERİ
class DanismanBilgileriSayfasi extends StatelessWidget {
  const DanismanBilgileriSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.2),
                    child: Icon(
                      Icons.person_pin_rounded,
                      size: 60,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Doç. Dr. Ayşe Yılmaz",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "Akademik Danışman",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  ListTile(
                    leading: Icon(
                      Icons.email,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text("E-Posta"),
                    subtitle: const Text("ayse.yilmaz@kampus.edu.tr"),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.room,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text("Ofis"),
                    subtitle: const Text("Mühendislik Fak. Kat 3 / Oda: 305"),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.access_time,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text("Görüşme Saatleri"),
                    subtitle: const Text(
                      "Pazartesi 13:00 - 15:00\nCuma 10:00 - 12:00",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 2. DERS SEÇİMİ (KAYIT)
class DersSecimiSayfasi extends StatefulWidget {
  const DersSecimiSayfasi({super.key});
  @override
  State<DersSecimiSayfasi> createState() => _DersSecimiSayfasiDurumu();
}

class _DersSecimiSayfasiDurumu extends State<DersSecimiSayfasi> {
  final int maksimumAkts = 30;
  bool onayaGonderildiMi = false;
  String danismanDurumu = "Seçim Bekleniyor";
  final List<SecilebilirDers> acilanDersler = [
    SecilebilirDers(
      kod: "CENG301",
      ad: "İşletim Sistemleri",
      akts: 6,
      zorunluMu: true,
      ogretimElemani: "Dr. C. Özkan",
      secildiMi: true,
    ),
    SecilebilirDers(
      kod: "CENG303",
      ad: "Mikroişlemciler",
      akts: 6,
      zorunluMu: true,
      ogretimElemani: "Prof. M. Demir",
      secildiMi: true,
    ),
    SecilebilirDers(
      kod: "CENG305",
      ad: "Yazılım Mühendisliği",
      akts: 5,
      zorunluMu: true,
      ogretimElemani: "Doç. Dr. A. Yılmaz",
      secildiMi: true,
    ),
    SecilebilirDers(
      kod: "ELEC301",
      ad: "Yapay Zekaya Giriş (Seç)",
      akts: 5,
      zorunluMu: false,
      ogretimElemani: "Prof. E. Kaya",
      secildiMi: false,
    ),
    SecilebilirDers(
      kod: "ELEC303",
      ad: "Siber Güvenlik (Seç)",
      akts: 5,
      zorunluMu: false,
      ogretimElemani: "Dr. B. Şahin",
      secildiMi: false,
    ),
  ];
  int get secilenAkts => acilanDersler
      .where((c) => c.secildiMi)
      .fold(0, (toplam, c) => toplam + c.akts);

  void _danismanaGonder() {
    if (secilenAkts == 0 || secilenAkts > maksimumAkts) return;
    setState(() {
      onayaGonderildiMi = true;
      danismanDurumu = "⏳ Danışman Onayında";
    });
  }

  @override
  Widget build(BuildContext context) {
    int akts = secilenAkts;
    bool limitAsildi = akts > maksimumAkts;
    final karanlikModMu = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "5. YARIYIL DERS KAYDI",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            "$akts",
                            style: TextStyle(
                              color: limitAsildi
                                  ? Colors.redAccent
                                  : (karanlikModMu
                                        ? Colors.white
                                        : Colors.black87),
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            " / $maksimumAkts AKTS",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: danismanDurumu.contains("✅")
                          ? const Color(0xFF065F46)
                          : (onayaGonderildiMi
                                ? Colors.orange.withOpacity(0.2)
                                : (karanlikModMu
                                      ? const Color(0xFF0F172A)
                                      : Colors.grey[100])),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: danismanDurumu.contains("✅")
                            ? const Color(0xFF34D399)
                            : (onayaGonderildiMi
                                  ? Colors.orangeAccent
                                  : Theme.of(context).colorScheme.primary),
                      ),
                    ),
                    child: Text(
                      danismanDurumu,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: danismanDurumu.contains("✅")
                            ? Colors.white
                            : (onayaGonderildiMi
                                  ? Colors.orangeAccent
                                  : Theme.of(context).colorScheme.primary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (akts / maksimumAkts).clamp(0.0, 1.0),
                color: limitAsildi
                    ? Colors.redAccent
                    : Theme.of(context).colorScheme.primary,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: acilanDersler.length,
            itemBuilder: (context, index) {
              final ders = acilanDersler[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: ders.secildiMi
                      ? BorderSide(
                          color: ders.zorunluMu
                              ? Colors.orangeAccent
                              : Theme.of(context).colorScheme.primary,
                          width: 1.5,
                        )
                      : BorderSide.none,
                ),
                color: ders.secildiMi
                    ? Theme.of(context).cardColor
                    : (karanlikModMu
                          ? const Color(0xFF0F172A).withOpacity(0.6)
                          : Colors.grey[200]),
                child: CheckboxListTile(
                  activeColor: ders.zorunluMu
                      ? Colors.orangeAccent
                      : Theme.of(context).colorScheme.primary,
                  checkColor: karanlikModMu
                      ? const Color(0xFF0F172A)
                      : Colors.white,
                  enabled: !onayaGonderildiMi && !danismanDurumu.contains("✅"),
                  value: ders.secildiMi,
                  onChanged: (val) {
                    setState(() {
                      ders.secildiMi = val ?? false;
                    });
                  },
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${ders.kod} - ${ders.ad}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: ders.zorunluMu
                              ? Colors.orange.withOpacity(0.2)
                              : Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ders.zorunluMu ? "Zorunlu" : "Seçmeli",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: ders.zorunluMu
                                ? Colors.orange
                                : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      "👤 ${ders.ogretimElemani}   |   🎖️ ${ders.akts} AKTS",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (!onayaGonderildiMi)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Theme.of(context).cardColor),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: limitAsildi || akts == 0
                      ? Colors.grey
                      : Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: limitAsildi || akts == 0 ? null : _danismanaGonder,
                icon: const Icon(Icons.send, color: Colors.white),
                label: const Text(
                  "DANIŞMAN ONAYINA GÖNDER",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// 3. NOT BİLGİSİ
class NotBilgisiSayfasi extends StatefulWidget {
  final List<Donem> tumDonemler;
  final String ogrenciAd;
  final String ogrenciNo;
  const NotBilgisiSayfasi({
    super.key,
    required this.tumDonemler,
    required this.ogrenciAd,
    required this.ogrenciNo,
  });
  @override
  State<NotBilgisiSayfasi> createState() => _NotBilgisiSayfasiDurumu();
}

class _NotBilgisiSayfasiDurumu extends State<NotBilgisiSayfasi> {
  late Donem _seciliDonem;
  @override
  void initState() {
    super.initState();
    _seciliDonem = widget.tumDonemler.lastWhere(
      (d) => d.aktifMi,
      orElse: () => widget.tumDonemler.last,
    );
  }

  @override
  Widget build(BuildContext context) {
    final karanlikModMu = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: karanlikModMu
                  ? const Color(0xFF1E293B)
                  : const Color(0xFF0284C7),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.ogrenciAd,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "No: ${widget.ogrenciNo}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: karanlikModMu
                              ? const Color(0xFF0F172A)
                              : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButton<Donem>(
                          value: _seciliDonem,
                          dropdownColor: karanlikModMu
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF0284C7),
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: Colors.white,
                          ),
                          underline: const SizedBox(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          items: widget.tumDonemler.map((Donem d) {
                            return DropdownMenuItem<Donem>(
                              value: d,
                              child: Text(d.ad),
                            );
                          }).toList(),
                          onChanged: (yeniDonem) {
                            if (yeniDonem != null)
                              setState(() {
                                _seciliDonem = yeniDonem;
                              });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _seciliDonem.donemOrtalamasi >= 2.0
                        ? const Color(0xFF065F46)
                        : const Color(0xFF7F1D1D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _seciliDonem.donemOrtalamasi >= 2.0
                          ? const Color(0xFF34D399)
                          : const Color(0xFFF87171),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "DÖNEM ORT.",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _seciliDonem.donemOrtalamasi.toStringAsFixed(2),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _seciliDonem.dersler.length,
              itemBuilder: (context, index) {
                final ders = _seciliDonem.dersler[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "${ders.kod} - ${ders.ad}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: ders.gectiMi
                                    ? Colors.green.withOpacity(0.2)
                                    : Colors.red.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                ders.harfNotu,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: ders.gectiMi
                                      ? (karanlikModMu
                                            ? const Color(0xFF4ADE80)
                                            : Colors.green[700])
                                      : Colors.redAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _bilgiRozetiOlustur(
                              context,
                              "Kredi",
                              "${ders.kredi}",
                              karanlikModMu,
                            ),
                            _bilgiRozetiOlustur(
                              context,
                              "Vize",
                              ders.vize == 0
                                  ? "-"
                                  : ders.vize.toStringAsFixed(0),
                              karanlikModMu,
                            ),
                            _bilgiRozetiOlustur(
                              context,
                              "Final",
                              ders.finalNotu == 0
                                  ? "-"
                                  : ders.finalNotu.toStringAsFixed(0),
                              karanlikModMu,
                            ),
                            _bilgiRozetiOlustur(
                              context,
                              "Ortalama",
                              ders.vize == 0
                                  ? "-"
                                  : ders.ortalama.toStringAsFixed(1),
                              karanlikModMu,
                              vurguluMu: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _bilgiRozetiOlustur(
    BuildContext context,
    String etiket,
    String deger,
    bool karanlikModMu, {
    bool vurguluMu = false,
  }) {
    return Column(
      children: [
        Text(
          etiket,
          style: TextStyle(
            fontSize: 12,
            color: karanlikModMu ? Colors.grey : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          deger,
          style: TextStyle(
            fontSize: 15,
            fontWeight: vurguluMu ? FontWeight.bold : FontWeight.w500,
            color: vurguluMu ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}

// 4. TRANSKRİPT
class TranskriptSayfasi extends StatelessWidget {
  final List<Donem> tumDonemler;
  const TranskriptSayfasi({super.key, required this.tumDonemler});
  @override
  Widget build(BuildContext context) {
    double toplamPuan = 0;
    int toplamKredi = 0;
    for (var d in tumDonemler) {
      for (var c in d.dersler) {
        if (c.harfNotu != '-') {
          toplamPuan += c.katsayi * c.kredi;
          toplamKredi += c.kredi;
        }
      }
    }
    double cgpa = toplamKredi == 0 ? 0.0 : toplamPuan / toplamKredi;
    final karanlikModMu = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "GENEL NOT ORTALAMASI",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cgpa.toStringAsFixed(2),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      "Tüm Dönemler",
                      style: TextStyle(
                        color: karanlikModMu
                            ? const Color(0xFF4ADE80)
                            : Colors.green[700],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.workspace_premium,
                  color: Theme.of(context).colorScheme.primary,
                  size: 40,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Dönemlere Göre AGNO Değişimi",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            height: 220,
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: tumDonemler.map((donem) {
                double barYukseklik = (donem.donemOrtalamasi / 4.0) * 100;
                bool guncelMi = donem.aktifMi;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        donem.donemOrtalamasi.toStringAsFixed(2),
                        style: TextStyle(
                          color: guncelMi
                              ? Theme.of(context).colorScheme.primary
                              : (karanlikModMu
                                    ? Colors.white70
                                    : Colors.black87),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 32,
                        height: barYukseklik,
                        decoration: BoxDecoration(
                          color: guncelMi
                              ? Theme.of(context).colorScheme.primary
                              : (karanlikModMu
                                    ? const Color(0xFF334155)
                                    : Colors.grey[300]),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          donem.ad.replaceFirst(" ", "\n"),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: guncelMi
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Dönem Detayları ve Not Dökümü",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...tumDonemler.reversed.map((donem) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ExpansionTile(
                initiallyExpanded: donem.aktifMi,
                shape: const Border(),
                iconColor: Theme.of(context).colorScheme.primary,
                title: Text(
                  donem.ad,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Dönem Ortalaması: ${donem.donemOrtalamasi.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: karanlikModMu
                        ? const Color(0xFF4ADE80)
                        : Colors.green[700],
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: donem.dersler
                    .map(
                      (ders) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 0,
                        ),
                        title: Text(
                          "${ders.kod} - ${ders.ad}",
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: karanlikModMu
                                ? const Color(0xFF0F172A)
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ders.harfNotu,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// 5. TRANSKRİPT SENARYOSU
class TranskriptSenaryosuSayfasi extends StatefulWidget {
  final Donem aktifDonem;
  const TranskriptSenaryosuSayfasi({super.key, required this.aktifDonem});
  @override
  State<TranskriptSenaryosuSayfasi> createState() =>
      _TranskriptSenaryosuSayfasiDurumu();
}

class _TranskriptSenaryosuSayfasiDurumu
    extends State<TranskriptSenaryosuSayfasi> {
  Map<String, String> beklenenNotlar = {};
  final double mevcutGNO = 2.85;
  final int tamamlananKredi = 60;
  @override
  void initState() {
    super.initState();
    for (var ders in widget.aktifDonem.dersler) {
      beklenenNotlar[ders.ad] = ders.harfNotu == '-' ? 'CC' : ders.harfNotu;
    }
  }

  double get yeniGNOHesapla {
    double toplamPuan = mevcutGNO * tamamlananKredi;
    int toplamYeniKredi = tamamlananKredi;
    for (var ders in widget.aktifDonem.dersler) {
      double katsayi = _katsayiGetir(beklenenNotlar[ders.ad]!);
      toplamPuan += katsayi * ders.kredi;
      toplamYeniKredi += ders.kredi;
    }
    return toplamYeniKredi == 0 ? 0.0 : toplamPuan / toplamYeniKredi;
  }

  double _katsayiGetir(String harf) {
    switch (harf) {
      case 'AA':
        return 4.0;
      case 'BA':
        return 3.5;
      case 'BB':
        return 3.0;
      case 'CB':
        return 2.5;
      case 'CC':
        return 2.0;
      case 'DC':
        return 1.5;
      case 'DD':
        return 1.0;
      case 'FD':
        return 0.5;
      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    double yeniGNO = yeniGNOHesapla;
    double fark = yeniGNO - mevcutGNO;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          color: Theme.of(context).cardColor,
          child: const Text(
            "AGNO Senaryo Hesaplayıcısı (Aktif Dönem)",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.aktifDonem.dersler.length,
            itemBuilder: (context, index) {
              final ders = widget.aktifDonem.dersler[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    ders.ad,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: DropdownButton<String>(
                    value: beklenenNotlar[ders.ad],
                    dropdownColor: Theme.of(context).cardColor,
                    items:
                        ['AA', 'BA', 'BB', 'CB', 'CC', 'DC', 'DD', 'FD', 'FF']
                            .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)),
                            )
                            .toList(),
                    onChanged: (deger) {
                      if (deger != null)
                        setState(() => beklenenNotlar[ders.ad] = deger);
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// 6. MÜFREDAT DURUM
class MufredatDurumSayfasi extends StatelessWidget {
  final List<Donem> tumDonemler;
  const MufredatDurumSayfasi({super.key, required this.tumDonemler});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tumDonemler.length,
      itemBuilder: (context, index) {
        final donem = tumDonemler[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ExpansionTile(
            title: Text(
              donem.ad,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            initiallyExpanded: donem.aktifMi,
            children: donem.dersler.map((ders) {
              bool isBasarili = ders.gectiMi;
              bool isAliniyor = ders.harfNotu == '-';
              Color statusColor = isAliniyor
                  ? Colors.orange
                  : (isBasarili ? Colors.green : Colors.red);
              String durumMetni = isAliniyor
                  ? "Alınıyor"
                  : (isBasarili
                        ? "Başarılı (${ders.harfNotu})"
                        : "Başarısız (${ders.harfNotu})");
              return ListTile(
                title: Text(
                  "${ders.kod} - ${ders.ad}",
                  style: const TextStyle(fontSize: 14),
                ),
                subtitle: Text(
                  "AKTS: ${ders.kredi}",
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    durumMetni,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

// 7. DEVAMSIZLIK DURUMU
class DevamsizlikSayfasi extends StatelessWidget {
  const DevamsizlikSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text("CENG202 - Mobil Programlama"),
            subtitle: Text("Kaçırılan: 8 / 16 Saat"),
            trailing: Text(
              "DEVAMLI",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Card(
          child: ListTile(
            title: Text("CENG204 - Veritabanı Yönetimi"),
            subtitle: Text("Kaçırılan: 18 / 16 Saat"),
            trailing: Text(
              "DEVAMSIZ",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

// 8. MEZUNİYET İLERLEME DURUMU
class MezuniyetIlerlemeSayfasi extends StatelessWidget {
  const MezuniyetIlerlemeSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  "MEZUNİYET İLERLEMESİ",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 24),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: CircularProgressIndicator(
                        value: 120 / 240,
                        strokeWidth: 12,
                        backgroundColor: Colors.grey[300],
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const Column(
                      children: [
                        Text(
                          "120",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "/ 240 AKTS",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  "Tahmini Kalan Süre: 4 Yarıyıl",
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _miniIlerlemeOlustur(
                  context,
                  "Zorunlu Ders",
                  90,
                  150,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _miniIlerlemeOlustur(
                  context,
                  "Seçmeli Ders",
                  30,
                  90,
                  Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniIlerlemeOlustur(
    BuildContext context,
    String baslik,
    int guncel,
    int toplam,
    Color renk,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            baslik,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: guncel / toplam,
            color: renk,
            backgroundColor: Colors.grey[300],
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Text(
            "$guncel / $toplam AKTS",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// 9. DERS VE ÖĞRETİM ELEMANI DEĞERLENDİRME ANKETLERİ (YENİ EKLENDİ!)
class AnketlerSayfasi extends StatelessWidget {
  const AnketlerSayfasi({super.key});

  void _anketDoldurmaPenceresiAc(
    BuildContext context,
    Anket anket,
    ObsSaglayici saglayici,
  ) {
    int yildizDers = 0;
    int yildizHoca = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${anket.dersKodu} Değerlendirmesi",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      anket.dersAdi,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Öğretim Elemanı: ${anket.hocaAdi}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const Divider(height: 32),

                    const Text(
                      "1. Dersin işlenişi ve materyal kalitesi nasıldı?",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < yildizDers ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 36,
                          ),
                          onPressed: () =>
                              setModalState(() => yildizDers = index + 1),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      "2. Öğretim elemanının derse ilgisi ve hakimiyeti nasıldı?",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < yildizHoca ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 36,
                          ),
                          onPressed: () =>
                              setModalState(() => yildizHoca = index + 1),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Görüş ve Önerileriniz (İsteğe Bağlı)",
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: (yildizDers > 0 && yildizHoca > 0)
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: (yildizDers > 0 && yildizHoca > 0)
                            ? () {
                                saglayici.anketTamamla(
                                  anket.id,
                                ); // Merkezi veriyi güncelle
                                Navigator.pop(context); // Pencereyi kapat
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Değerlendirmeniz başarıyla kaydedildi. Teşekkürler!",
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            : null,
                        child: const Text(
                          "ANKETİ GÖNDER",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Provider üzerinden anket listesini dinliyoruz
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: saglayici.anketler.length,
          itemBuilder: (context, index) {
            final anket = saglayici.anketler[index];
            final karanlikModMu =
                Theme.of(context).brightness == Brightness.dark;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: anket.tamamlandiMi
                      ? Colors.transparent
                      : Theme.of(context).colorScheme.primary,
                  width: 1,
                ),
              ),
              color: anket.tamamlandiMi
                  ? (karanlikModMu
                        ? const Color(0xFF0F172A).withOpacity(0.5)
                        : Colors.grey[200])
                  : Theme.of(context).cardColor,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Icon(
                  anket.tamamlandiMi
                      ? Icons.check_circle
                      : Icons.pending_actions,
                  color: anket.tamamlandiMi ? Colors.green : Colors.orange,
                  size: 36,
                ),
                title: Text(
                  "${anket.dersKodu} - ${anket.dersAdi}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Hoca: ${anket.hocaAdi}"),
                trailing: anket.tamamlandiMi
                    ? const Text(
                        "Tamamlandı",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                        ),
                        onPressed: () => _anketDoldurmaPenceresiAc(
                          context,
                          anket,
                          saglayici,
                        ),
                        child: const Text(
                          "Doldur",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}

// 10. DERS PROGRAMI
class DersProgramiSayfasi extends StatelessWidget {
  const DersProgramiSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.access_time),
            title: Text("CENG202 - Mobil Programlama"),
            subtitle: Text("Pzt 09:00 - Lab 3"),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.access_time),
            title: Text("CENG204 - Veritabanı Yönetimi"),
            subtitle: Text("Çar 09:00 - Amfi B"),
          ),
        ),
      ],
    );
  }
}

// 11. SINAV TAKVİMİ
class SinavTakvimiSayfasi extends StatelessWidget {
  const SinavTakvimiSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text("CENG202 - Mobil Prog. (Final)"),
            subtitle: Text("18 Mayıs 2026 - Amfi A"),
            trailing: Text(
              "YAKLAŞIYOR",
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ),
      ],
    );
  }
}

// 12. AKADEMİK TAKVİM
class AkademikTakvimSayfasi extends StatelessWidget {
  const AkademikTakvimSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> takvim = [
      {
        "tarih": "15 Eylül 2026",
        "olay": "Güz Yarıyılı Ders Kayıtları Başlangıcı",
        "tip": "kayit",
      },
      {"tarih": "28 Eylül 2026", "olay": "Derslerin Başlaması", "tip": "ders"},
      {
        "tarih": "29 Ekim 2026",
        "olay": "Cumhuriyet Bayramı (Tatil)",
        "tip": "tatil",
      },
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: takvim.length,
      itemBuilder: (context, index) {
        final eleman = takvim[index];
        IconData ikon;
        Color renk;
        if (eleman["tip"] == "tatil") {
          ikon = Icons.beach_access;
          renk = Colors.redAccent;
        } else if (eleman["tip"] == "kayit") {
          ikon = Icons.app_registration;
          renk = Colors.greenAccent;
        } else {
          ikon = Icons.menu_book;
          renk = Theme.of(context).colorScheme.primary;
        }
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: renk.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(ikon, color: renk),
            ),
            title: Text(
              eleman["olay"],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              eleman["tarih"],
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        );
      },
    );
  }
}

// 13. STAJ İŞLEMLERİ
class StajIslemleriSayfasi extends StatelessWidget {
  const StajIslemleriSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Zorunlu Staj Durumu",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 36,
              ),
              title: const Text(
                "Yaz Stajı I (Donanım)",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text("Süre: 20 İş Günü\nKurum: Arçelik A.Ş."),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "Tamamlandı",
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text("Yeni Staj Başvurusu"),
      ),
    );
  }
}

// 14. HARÇ BİLGİLERİ
class HarcBilgileriSayfasi extends StatelessWidget {
  const HarcBilgileriSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.payment, color: Colors.red),
            title: Text("Aktif Dönem Borcu"),
            trailing: Text(
              "1.250,00 TL",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ),
      ],
    );
  }
}

// 15. DİĞER BELGELER
class BelgeTalebiSayfasi extends StatelessWidget {
  const BelgeTalebiSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.description, color: Colors.blue),
              title: const Text("Öğrenci Belgesi"),
              subtitle: const Text("Durum: Hazır"),
              trailing: const Icon(Icons.download, color: Colors.green),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text("Yeni Talep"),
      ),
    );
  }
}

// 16. KAMPÜS KART VE YEMEKHANE
class KampusKartSayfasi extends StatelessWidget {
  final String ogrenciAd;
  final String ogrenciNo;
  const KampusKartSayfasi({
    super.key,
    required this.ogrenciAd,
    required this.ogrenciNo,
  });

  void _qrKodGoster(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Geçiş QR Kodunuz",
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Icon(Icons.qr_code_2, size: 200, color: Colors.black),
            const SizedBox(height: 20),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 30.0, end: 0.0),
              duration: const Duration(seconds: 30),
              builder: (context, deger, child) {
                return Column(
                  children: [
                    LinearProgressIndicator(
                      value: deger / 30,
                      backgroundColor: Colors.grey[300],
                      color: deger > 10 ? Colors.green : Colors.red,
                      minHeight: 10,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Karekod ${deger.toInt()} saniye içinde yenilenecek",
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                  ],
                );
              },
              onEnd: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("QR Kod süresi doldu!")),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final karanlikModMu = Theme.of(context).brightness == Brightness.dark;
    final bugunTarih =
        "${DateTime.now().day.toString().padLeft(2, '0')}.${DateTime.now().month.toString().padLeft(2, '0')}.${DateTime.now().year}";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A8A),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 30,
                    ),
                    Text(
                      "KAMPÜSKART",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Text(
                  "Güncel Bakiye",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const Text(
                  "145.50 TL",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ogrenciAd.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ogrenciNo,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1E3A8A),
                      ),
                      onPressed: () => _qrKodGoster(context),
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text("QR ÜRET"),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Günün Yemek Menüsü",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                bugunTarih,
                style: TextStyle(
                  color: karanlikModMu ? Colors.grey : Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _yemekSatiriOlustur(
                  Icons.soup_kitchen,
                  "Mercimek Çorbası",
                  "Başlangıç",
                  karanlikModMu,
                ),
                const Divider(height: 1),
                _yemekSatiriOlustur(
                  Icons.set_meal,
                  "Orman Kebabı",
                  "Ana Yemek",
                  karanlikModMu,
                ),
                const Divider(height: 1),
                _yemekSatiriOlustur(
                  Icons.rice_bowl,
                  "Tereyağlı Pirinç Pilavı",
                  "Yardımcı Yemek",
                  karanlikModMu,
                ),
                const Divider(height: 1),
                _yemekSatiriOlustur(
                  Icons.apple,
                  "Mevsim Meyveleri",
                  "Tatlı / Meyve",
                  karanlikModMu,
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withOpacity(0.15),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "🌱 Vejetaryen: Zeytinyağlı Enginar",
                        style: TextStyle(
                          color: karanlikModMu
                              ? const Color(0xFF4ADE80)
                              : Colors.green[800],
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        "🔥 850 kcal",
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _yemekSatiriOlustur(
    IconData ikon,
    String yemekAdi,
    String tur,
    bool karanlikModMu,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: karanlikModMu ? const Color(0xFF0F172A) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          ikon,
          color: karanlikModMu ? Colors.white70 : Colors.black87,
        ),
      ),
      title: Text(
        yemekAdi,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Text(
        tur,
        style: const TextStyle(color: Colors.grey, fontSize: 13),
      ),
    );
  }
}

// 17. DUYURULAR
class DuyurularSayfasi extends StatelessWidget {
  final List<Duyuru> duyurular;
  final VoidCallback sayfayiGuncelle;
  const DuyurularSayfasi({
    super.key,
    required this.duyurular,
    required this.sayfayiGuncelle,
  });
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: duyurular.length,
      itemBuilder: (context, index) {
        final duyuru = duyurular[index];
        return Card(
          child: ListTile(
            title: Text(
              duyuru.baslik,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(duyuru.icerik),
            onTap: () {
              duyuru.okunduMu = true;
              sayfayiGuncelle();
            },
          ),
        );
      },
    );
  }
}
