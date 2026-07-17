import 'dart:async';
import 'package:flutter/material.dart';

// --- GLOBAL TEMA YÖNETİCİSİ ---
final ValueNotifier<ThemeMode> temaNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  runApp(const ObsApp());
}

class ObsApp extends StatelessWidget {
  const ObsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaNotifier,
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

          home: const LoginScreen(),
        );
      },
    );
  }
}

// --- 1. GİRİŞ EKRANI ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noController = TextEditingController(text: "20231024050");
  final _sifreController = TextEditingController(text: "123456");
  bool _sifreGizli = true;
  String _hataMesaji = "";

  void _girisYap() {
    if (_formKey.currentState!.validate()) {
      if (_noController.text == "20231024050" &&
          _sifreController.text == "123456") {
        setState(() => _hataMesaji = "");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AnaAnahtarEkran(
              ogrenciNo: _noController.text,
              ogrenciAd: "Ahmet Yılmaz",
            ),
          ),
        );
      } else {
        setState(() => _hataMesaji = "Hatalı öğrenci numarası veya şifre!");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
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
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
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
                  controller: _noController,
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
                  validator: (val) =>
                      val == null || val.isEmpty ? "Numaranızı girin" : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _sifreController,
                  obscureText: _sifreGizli,
                  decoration: InputDecoration(
                    labelText: "Şifre",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _sifreGizli ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () =>
                          setState(() => _sifreGizli = !_sifreGizli),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                  validator: (val) =>
                      val == null || val.isEmpty ? "Şifrenizi girin" : null,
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

// --- VERİ MODELLERİ ---
class Course {
  String name;
  int credit;
  double vize;
  double finalNotu;
  String? harfKesen;
  Course({
    required this.name,
    required this.credit,
    required this.vize,
    required this.finalNotu,
    this.harfKesen,
  });
  double get ortalama => (vize * 0.4) + (finalNotu * 0.6);
  String get harfNotu {
    if (harfKesen != null) return harfKesen!;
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

  bool get gectiMi => harfNotu != 'FF' && harfNotu != 'FD';
}

class Exam {
  String courseName;
  String type;
  DateTime date;
  String classroom;
  Exam({
    required this.courseName,
    required this.type,
    required this.date,
    required this.classroom,
  });
}

class Announcement {
  String id;
  String title;
  String sender;
  String date;
  String content;
  bool isRead;
  Announcement({
    required this.id,
    required this.title,
    required this.sender,
    required this.date,
    required this.content,
    this.isRead = false,
  });
}

class Semester {
  String name;
  double agno;
  List<Course> courses;
  Semester({required this.name, required this.agno, required this.courses});
}

class SelectableCourse {
  String code;
  String name;
  int akts;
  bool isCompulsory;
  String instructor;
  bool isSelected;
  SelectableCourse({
    required this.code,
    required this.name,
    required this.akts,
    required this.isCompulsory,
    required this.instructor,
    this.isSelected = false,
  });
}

// --- 2. SOL MENÜ VE SAYFA YÖNETİCİSİ ---
class AnaAnahtarEkran extends StatefulWidget {
  final String ogrenciNo;
  final String ogrenciAd;
  const AnaAnahtarEkran({
    super.key,
    required this.ogrenciNo,
    required this.ogrenciAd,
  });

  @override
  State<AnaAnahtarEkran> createState() => _AnaAnahtarEkranState();
}

class _AnaAnahtarEkranState extends State<AnaAnahtarEkran> {
  int _secilenSayfa = 0;

  final List<Course> _dersler = [
    Course(
      name: "Mobil Programlama (Flutter)",
      credit: 4,
      vize: 85,
      finalNotu: 90,
    ),
    Course(
      name: "Veri Yapıları ve Algoritmalar",
      credit: 4,
      vize: 65,
      finalNotu: 75,
    ),
    Course(
      name: "Veritabanı Yönetim Sistemleri",
      credit: 3,
      vize: 45,
      finalNotu: 50,
    ),
    Course(name: "Ayrık Matematik", credit: 3, vize: 30, finalNotu: 40),
  ];

  final List<Announcement> _duyurular = [
    Announcement(
      id: "1",
      title: "Sınav Programı Açıklandı",
      sender: "Öğrenci İşleri",
      date: "16 Tem",
      content: "2025-2026 Eğitim yılı sınav tarihleri yayınlanmıştır.",
      isRead: false,
    ),
    Announcement(
      id: "2",
      title: "Derslik Değişikliği",
      sender: "Dr. Öğr. Üyesi",
      date: "15 Tem",
      content: "Laboratuvar dersimiz Lab-1 sınıfına alınmıştır.",
      isRead: false,
    ),
  ];

  void _cikisYap() => Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),
  );

  @override
  Widget build(BuildContext context) {
    int okunmamisSayisi = _duyurular.where((d) => !d.isRead).length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> sayfalar = [
      OzlukBilgileriSayfasi(
        ogrenciAd: widget.ogrenciAd,
        ogrenciNo: widget.ogrenciNo,
      ), // 0
      const DersSecimiSayfasi(), // 1
      NotBilgisiSayfasi(
        dersler: _dersler,
        ogrenciAd: widget.ogrenciAd,
        ogrenciNo: widget.ogrenciNo,
      ), // 2
      const TranskriptSayfasi(), // 3
      TranskriptSenaryosuSayfasi(dersler: _dersler), // 4
      const MufredatDurumSayfasi(), // 5
      const DevamsizlikSayfasi(), // 6
      const DersProgramiSayfasi(), // 7
      const SinavTakvimiSayfasi(), // 8
      const AkademikTakvimSayfasi(), // 9
      const HarcBilgileriSayfasi(), // 10
      const BelgeTalebiSayfasi(), // 11
      KampusKartSayfasi(
        ogrenciAd: widget.ogrenciAd,
        ogrenciNo: widget.ogrenciNo,
      ), // 12
      DuyurularSayfasi(
        duyurular: _duyurular,
        onUpdate: () => setState(() {}),
      ), // 13
    ];

    final List<String> sayfaBasliklari = [
      "Özlük Bilgileri",
      "Ders Kayıt",
      "Not Listesi",
      "Transkript",
      "Transkript Senaryosu",
      "Müfredat Durumu",
      "Devamsızlık Durumu",
      "Ders Programı",
      "Sınav Takvimi",
      "Akademik Takvim",
      "Harç Bilgileri",
      "Diğer Belgeler",
      "Kampüs Kart & Yemek",
      "Genel Duyurular",
    ];

    // Akıllı Menü Hafızası (Hangi sayfadaysan o kategori açık kalır)
    bool isGenelExpanded = [7, 8, 9, 12, 13].contains(_secilenSayfa);
    bool isDersExpanded = [1, 2, 3, 4, 5, 6].contains(_secilenSayfa);
    bool isFinansExpanded = [10, 11].contains(_secilenSayfa);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          sayfaBasliklari[_secilenSayfa],
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: isDark ? Colors.amberAccent : const Color(0xFF0284C7),
            ),
            onPressed: () {
              temaNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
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
                onPressed: () => setState(() => _secilenSayfa = 13),
              ),
              if (okunmamisSayisi > 0)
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
                      "$okunmamisSayisi",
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
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF0284C7),
              ),
              accountName: Text(
                widget.ogrenciAd,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
              accountEmail: Text(
                "No: ${widget.ogrenciNo}\nBilgisayar Mühendisliği",
                style: TextStyle(
                  color: isDark ? const Color(0xFF38BDF8) : Colors.white70,
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: isDark
                    ? const Color(0xFF38BDF8)
                    : Colors.white,
                child: Icon(
                  Icons.person,
                  size: 40,
                  color: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF0284C7),
                ),
              ),
            ),

            _buildDrawerItem(
              Icons.person_outline,
              "Özlük Bilgileri",
              0,
              isDark,
              isSubItem: false,
            ),
            const Divider(),

            // --- AÇILIR KAPANIR MENÜLER (EXPANSION TILES) ---

            // 1. GENEL İŞLEMLER (ÜSTE ALINDI)
            Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ), // Kenarlıkları gizler
              child: ExpansionTile(
                initiallyExpanded: isGenelExpanded, // Akıllı hafıza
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
                  _buildDrawerItem(
                    Icons.calendar_today_outlined,
                    "Ders Programı",
                    7,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.timer_outlined,
                    "Sınav Takvimi",
                    8,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.date_range,
                    "Akademik Takvim",
                    9,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.credit_card,
                    "Kampüs Kart & Yemek",
                    12,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.campaign_outlined,
                    "Genel Duyurular",
                    13,
                    isDark,
                    badgeCount: okunmamisSayisi,
                  ),
                ],
              ),
            ),

            // 2. DERS VE DÖNEM İŞLEMLERİ (ALTA ALINDI)
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: isDersExpanded,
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
                  _buildDrawerItem(
                    Icons.app_registration,
                    "Ders Kayıt",
                    1,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.assessment_outlined,
                    "Not Listesi",
                    2,
                    isDark,
                  ),
                  _buildDrawerItem(Icons.timeline, "Transkript", 3, isDark),
                  _buildDrawerItem(
                    Icons.science_outlined,
                    "Transkript Senaryosu",
                    4,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.schema_outlined,
                    "Müfredat Durum",
                    5,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.rule_outlined,
                    "Devamsızlık Durumu",
                    6,
                    isDark,
                  ),
                ],
              ),
            ),

            // 3. FİNANS VE BELGE İŞLEMLERİ
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: isFinansExpanded,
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
                  _buildDrawerItem(
                    Icons.payments_outlined,
                    "Harç Bilgileri",
                    10,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.description_outlined,
                    "Diğer Belgeler",
                    11,
                    isDark,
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
  }

  // isSubItem: true ise soldan biraz boşluk (padding) bırakır ki alt menü olduğu anlaşılsın.
  Widget _buildDrawerItem(
    IconData icon,
    String title,
    int index,
    bool isDark, {
    int badgeCount = 0,
    bool isSubItem = true,
  }) {
    bool isSelected = _secilenSayfa == index;
    return ListTile(
      contentPadding: EdgeInsets.only(
        left: isSubItem ? 32.0 : 16.0,
        right: 16.0,
      ),
      leading: Icon(
        icon,
        color: isSelected
            ? Theme.of(context).colorScheme.primary
            : (isDark ? Colors.grey[400] : Colors.grey[700]),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : (isDark ? Colors.grey[300] : Colors.grey[800]),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 14,
        ),
      ),
      trailing: badgeCount > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "$badgeCount Yeni",
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            )
          : null,
      selected: isSelected,
      selectedTileColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
      onTap: () {
        setState(() => _secilenSayfa = index);
        Navigator.pop(context);
      },
    );
  }
}

// --- EKRAN VİDGETLARI ---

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
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          _buildInfoCard(context, "Akademik Bilgiler", [
            _buildInfoRow("Fakülte", "Mühendislik Fakültesi"),
            _buildInfoRow("Bölüm", "Bilgisayar Mühendisliği"),
            _buildInfoRow("Sınıf", "2. Sınıf"),
            _buildInfoRow("Danışman", "Doç. Dr. Ayşe Yılmaz"),
          ]),
          const SizedBox(height: 16),
          _buildInfoCard(context, "İletişim Bilgileri", [
            _buildInfoRow("E-Posta (Okul)", "$ogrenciNo@kampus.edu.tr"),
            _buildInfoRow("Telefon", "+90 555 123 4567"),
            _buildInfoRow("Adres", "İstanbul / Türkiye"),
          ]),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// 1. DERS SEÇİMİ (KAYIT)
class DersSecimiSayfasi extends StatefulWidget {
  const DersSecimiSayfasi({super.key});
  @override
  State<DersSecimiSayfasi> createState() => _DersSecimiSayfasiState();
}

class _DersSecimiSayfasiState extends State<DersSecimiSayfasi> {
  final int maxAkts = 30;
  bool isSubmitted = false;
  String advisorStatus = "Seçim Bekleniyor";
  final List<SelectableCourse> acilanDersler = [
    SelectableCourse(
      code: "CENG301",
      name: "Mobil Programlama",
      akts: 6,
      isCompulsory: true,
      instructor: "Dr. A. Veli",
      isSelected: true,
    ),
    SelectableCourse(
      code: "CENG303",
      name: "Veri Yapıları",
      akts: 7,
      isCompulsory: true,
      instructor: "Doç. Dr. A. Yılmaz",
      isSelected: true,
    ),
    SelectableCourse(
      code: "CENG305",
      name: "Veritabanı Yönetimi",
      akts: 6,
      isCompulsory: true,
      instructor: "Prof. M. Demir",
      isSelected: true,
    ),
    SelectableCourse(
      code: "ELEC201",
      name: "Yapay Zeka (Seç)",
      akts: 5,
      isCompulsory: false,
      instructor: "Prof. E. Kaya",
      isSelected: false,
    ),
  ];
  int get secilenAkts => acilanDersler
      .where((c) => c.isSelected)
      .fold(0, (sum, c) => sum + c.akts);

  void _danismanaGonder() {
    if (secilenAkts == 0 || secilenAkts > maxAkts) return;
    setState(() {
      isSubmitted = true;
      advisorStatus = "⏳ Danışman Onayında";
    });
  }

  @override
  Widget build(BuildContext context) {
    int akts = secilenAkts;
    bool limitAsildi = akts > maxAkts;
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                        "DÖNEMLİK AKTS YÜKÜ",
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
                                  : (isDark ? Colors.white : Colors.black87),
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            " / $maxAkts AKTS",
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
                      color: advisorStatus.contains("✅")
                          ? const Color(0xFF065F46)
                          : (isSubmitted
                                ? Colors.orange.withOpacity(0.2)
                                : (isDark
                                      ? const Color(0xFF0F172A)
                                      : Colors.grey[100])),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: advisorStatus.contains("✅")
                            ? const Color(0xFF34D399)
                            : (isSubmitted
                                  ? Colors.orangeAccent
                                  : Theme.of(context).colorScheme.primary),
                      ),
                    ),
                    child: Text(
                      advisorStatus,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: advisorStatus.contains("✅")
                            ? Colors.white
                            : (isSubmitted
                                  ? Colors.orangeAccent
                                  : Theme.of(context).colorScheme.primary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (akts / maxAkts).clamp(0.0, 1.0),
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
                  side: ders.isSelected
                      ? BorderSide(
                          color: ders.isCompulsory
                              ? Colors.orangeAccent
                              : Theme.of(context).colorScheme.primary,
                          width: 1.5,
                        )
                      : BorderSide.none,
                ),
                color: ders.isSelected
                    ? Theme.of(context).cardColor
                    : (isDark
                          ? const Color(0xFF0F172A).withOpacity(0.6)
                          : Colors.grey[200]),
                child: CheckboxListTile(
                  activeColor: ders.isCompulsory
                      ? Colors.orangeAccent
                      : Theme.of(context).colorScheme.primary,
                  checkColor: isDark ? const Color(0xFF0F172A) : Colors.white,
                  enabled: !isSubmitted && !advisorStatus.contains("✅"),
                  value: ders.isSelected,
                  onChanged: (val) {
                    setState(() {
                      ders.isSelected = val ?? false;
                    });
                  },
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${ders.code} - ${ders.name}",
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
                          color: ders.isCompulsory
                              ? Colors.orange.withOpacity(0.2)
                              : Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ders.isCompulsory ? "Zorunlu" : "Seçmeli",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: ders.isCompulsory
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
                      "👤 ${ders.instructor}   |   🎖️ ${ders.akts} AKTS",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (!isSubmitted)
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

// 2. NOT LİSTESİ
class NotBilgisiSayfasi extends StatelessWidget {
  final List<Course> dersler;
  final String ogrenciAd;
  final String ogrenciNo;
  const NotBilgisiSayfasi({
    super.key,
    required this.dersler,
    required this.ogrenciAd,
    required this.ogrenciNo,
  });
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dersler.length,
      itemBuilder: (context, index) {
        final ders = dersler[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        ders.name,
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
                              ? (isDark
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
                    _buildInfoBadge(context, "Kredi", "${ders.credit}"),
                    _buildInfoBadge(
                      context,
                      "Vize",
                      ders.vize.toStringAsFixed(0),
                    ),
                    _buildInfoBadge(
                      context,
                      "Final",
                      ders.finalNotu.toStringAsFixed(0),
                    ),
                    _buildInfoBadge(
                      context,
                      "Ortalama",
                      ders.ortalama.toStringAsFixed(1),
                      isHighlight: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoBadge(
    BuildContext context,
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
            color: isHighlight ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}

// 3. TRANSKRİPT
class TranskriptSayfasi extends StatelessWidget {
  const TranskriptSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    final List<Semester> donemler = [
      Semester(
        name: "1. Sınıf Güz",
        agno: 2.85,
        courses: [
          Course(
            name: "Programlama Temelleri",
            credit: 4,
            vize: 70,
            finalNotu: 80,
            harfKesen: "BB",
          ),
        ],
      ),
      Semester(
        name: "1. Sınıf Bahar",
        agno: 3.10,
        courses: [
          Course(
            name: "Nesne Yönelimli Programlama",
            credit: 4,
            vize: 80,
            finalNotu: 85,
            harfKesen: "BA",
          ),
        ],
      ),
    ];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 220,
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: donemler.map((donem) {
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        donem.agno.toStringAsFixed(2),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 32,
                        height: (donem.agno / 4.0) * 100,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          donem.name.replaceFirst(" ", "\n"),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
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
          ...donemler.reversed.map(
            (donem) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(
                  donem.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Dönem Ort: ${donem.agno}",
                  style: TextStyle(
                    color: isDark ? const Color(0xFF4ADE80) : Colors.green[700],
                  ),
                ),
                children: donem.courses
                    .map(
                      (ders) => ListTile(
                        title: Text(ders.name),
                        trailing: Text(
                          ders.harfNotu,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 4. TRANSKRİPT SENARYOSU
class TranskriptSenaryosuSayfasi extends StatefulWidget {
  final List<Course> dersler;
  const TranskriptSenaryosuSayfasi({super.key, required this.dersler});
  @override
  State<TranskriptSenaryosuSayfasi> createState() =>
      _TranskriptSenaryosuSayfasiState();
}

class _TranskriptSenaryosuSayfasiState
    extends State<TranskriptSenaryosuSayfasi> {
  Map<String, String> beklenenNotlar = {};
  final double mevcutGNO = 2.85;
  final int tamamlananKredi = 60;
  @override
  void initState() {
    super.initState();
    for (var ders in widget.dersler) {
      beklenenNotlar[ders.name] = ders.harfNotu;
    }
  }

  double get yeniGNOHesapla {
    double toplamPuan = mevcutGNO * tamamlananKredi;
    int toplamYeniKredi = tamamlananKredi;
    for (var ders in widget.dersler) {
      double katsayi = _getKatsayi(beklenenNotlar[ders.name]!);
      toplamPuan += katsayi * ders.credit;
      toplamYeniKredi += ders.credit;
    }
    return toplamYeniKredi == 0 ? 0.0 : toplamPuan / toplamYeniKredi;
  }

  double _getKatsayi(String harf) {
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  const Text(
                    "Mevcut GNO",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    mevcutGNO.toStringAsFixed(2),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Icon(Icons.arrow_forward_rounded, color: Colors.grey),
              Column(
                children: [
                  const Text(
                    "Senaryo GNO",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    yeniGNO.toStringAsFixed(2),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: fark >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          width: double.infinity,
          color: fark >= 0
              ? Colors.green.withOpacity(0.1)
              : Colors.red.withOpacity(0.1),
          child: Text(
            fark >= 0
                ? "Ortalamanız artıyor (+${fark.toStringAsFixed(2)})"
                : "Ortalamanız düşüyor (${fark.toStringAsFixed(2)})",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: fark >= 0 ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            "Beklenen Harf Notlarını Seçiniz",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: widget.dersler.length,
            itemBuilder: (context, index) {
              final ders = widget.dersler[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    ders.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    "Kredi: ${ders.credit} | Mevcut: ${ders.harfNotu}",
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: DropdownButton<String>(
                    value: beklenenNotlar[ders.name],
                    items:
                        ['AA', 'BA', 'BB', 'CB', 'CC', 'DC', 'DD', 'FD', 'FF']
                            .map(
                              (String value) => DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                    onChanged: (nv) {
                      if (nv != null)
                        setState(() {
                          beklenenNotlar[ders.name] = nv;
                        });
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

// 5. MÜFREDAT DURUM
class MufredatDurumSayfasi extends StatelessWidget {
  const MufredatDurumSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ExpansionTile(
            title: const Text("1. Yarıyıl (Tamamlandı)"),
            children: [
              ListTile(
                title: const Text("MATH101 - Matematik I"),
                trailing: Text(
                  "Başarılı (BA)",
                  style: TextStyle(color: Colors.green[400]),
                ),
              ),
              ListTile(
                title: const Text("PHYS101 - Fizik I"),
                trailing: Text(
                  "Başarılı (CB)",
                  style: TextStyle(color: Colors.green[400]),
                ),
              ),
            ],
          ),
        ),
        Card(
          child: ExpansionTile(
            initiallyExpanded: true,
            title: const Text("3. Yarıyıl (Aktif)"),
            children: [
              ListTile(
                title: const Text("CENG201 - Nesne Yönelimli Prog."),
                trailing: Text(
                  "Alınıyor",
                  style: TextStyle(color: Colors.orange[400]),
                ),
              ),
              ListTile(
                title: const Text("CENG203 - Veri Yapıları"),
                trailing: Text(
                  "Alınıyor",
                  style: TextStyle(color: Colors.orange[400]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// 6. DEVAMSIZLIK DURUMU
class DevamsizlikSayfasi extends StatelessWidget {
  const DevamsizlikSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text("Mobil Programlama"),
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
            title: Text("Veri Yapıları"),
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

// 7. DERS PROGRAMI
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
            title: Text("Mobil Programlama"),
            subtitle: Text("Pzt 09:00 - Lab 3"),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.access_time),
            title: Text("Veri Yapıları"),
            subtitle: Text("Çar 09:00 - Amfi B"),
          ),
        ),
      ],
    );
  }
}

// 8. SINAV TAKVİMİ
class SinavTakvimiSayfasi extends StatelessWidget {
  const SinavTakvimiSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text("Mobil Programlama - Final"),
            subtitle: Text("18 Temmuz 2026 - Amfi A"),
            trailing: Text(
              "YAKLAŞIYOR",
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ),
        Card(
          child: ListTile(
            title: Text("Ayrık Matematik - Vize"),
            subtitle: Text("10 Mayıs 2026 - D102"),
            trailing: Text("TAMAMLANDI", style: TextStyle(color: Colors.green)),
          ),
        ),
      ],
    );
  }
}

// 9. AKADEMİK TAKVİM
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
      {
        "tarih": "15-23 Kasım 2026",
        "olay": "Ara Sınavlar (Vize) Haftası",
        "tip": "sinav",
      },
      {
        "tarih": "10-22 Ocak 2027",
        "olay": "Dönem Sonu Sınavları (Final)",
        "tip": "sinav",
      },
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: takvim.length,
      itemBuilder: (context, index) {
        final item = takvim[index];
        IconData ikon;
        Color renk;
        if (item["tip"] == "tatil") {
          ikon = Icons.beach_access;
          renk = Colors.redAccent;
        } else if (item["tip"] == "sinav") {
          ikon = Icons.edit_document;
          renk = Colors.orangeAccent;
        } else if (item["tip"] == "kayit") {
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
              item["olay"],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              item["tarih"],
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        );
      },
    );
  }
}

// 10. HARÇ BİLGİLERİ
class HarcBilgileriSayfasi extends StatelessWidget {
  const HarcBilgileriSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.redAccent),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.account_balance,
                  color: Colors.redAccent,
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  "AKTİF DÖNEM BORCU",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "1.250,00 TL",
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {},
                  icon: const Icon(Icons.payment),
                  label: const Text("Kredi Kartı İle Öde"),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Geçmiş Ödemeler",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text("Bahar Yarıyılı Harcı"),
              subtitle: const Text("Ödendi: 12 Şubat 2026"),
              trailing: const Text(
                "1.250,00 TL",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 11. DİĞER BELGELER / BELGE TALEBİ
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
              title: const Text("Öğrenci Belgesi (Türkçe)"),
              subtitle: const Text("Durum: E-İmzalı Hazır"),
              trailing: IconButton(
                icon: const Icon(Icons.download, color: Colors.green),
                onPressed: () {},
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.description, color: Colors.blue),
              title: const Text("Transkript (İngilizce)"),
              subtitle: const Text("Durum: Hazırlanıyor..."),
              trailing: const Padding(
                padding: EdgeInsets.all(8.0),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Yeni Belge Talebi Oluşturuldu.")),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("Yeni Talep"),
      ),
    );
  }
}

// 12. KAMPÜS KART
class KampusKartSayfasi extends StatelessWidget {
  final String ogrenciAd;
  final String ogrenciNo;
  const KampusKartSayfasi({
    super.key,
    required this.ogrenciAd,
    required this.ogrenciNo,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF1E3A8A),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "KAMPÜSKART",
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "145.50 TL",
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              ogrenciAd,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 13. DUYURULAR
class DuyurularSayfasi extends StatelessWidget {
  final List<Announcement> duyurular;
  final VoidCallback onUpdate;
  const DuyurularSayfasi({
    super.key,
    required this.duyurular,
    required this.onUpdate,
  });
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: duyurular.length,
      itemBuilder: (context, index) {
        final d = duyurular[index];
        return Card(
          child: ListTile(
            title: Text(
              d.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(d.content),
            onTap: () {
              d.isRead = true;
              onUpdate();
            },
          ),
        );
      },
    );
  }
}
