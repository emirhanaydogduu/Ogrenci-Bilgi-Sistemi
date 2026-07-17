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

// --- VERİ MODELLERİ (MERKEZİ YAPI) ---
class Course {
  String code;
  String name;
  int credit;
  double vize;
  double finalNotu;
  String? harfKesen;
  Course({
    required this.code,
    required this.name,
    required this.credit,
    required this.vize,
    required this.finalNotu,
    this.harfKesen,
  });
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

class Semester {
  String name;
  bool isActive;
  List<Course> courses;
  Semester({required this.name, required this.isActive, required this.courses});
  double get donemOrtalamasi {
    if (courses.isEmpty) return 0.0;
    double toplamPuan = 0;
    int toplamKredi = 0;
    for (var ders in courses) {
      if (ders.harfNotu != '-') {
        toplamPuan += ders.katsayi * ders.credit;
        toplamKredi += ders.credit;
      }
    }
    return toplamKredi == 0 ? 0.0 : toplamPuan / toplamKredi;
  }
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

// --- 2. SOL MENÜ VE SAYFA YÖNETİCİSİ (ANA ŞASİ) ---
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

  // MERKEZİ VERİ TABANI SİMÜLASYONU
  final List<Semester> _tumDonemler = [
    Semester(
      name: "1. Yarıyıl (Güz)",
      isActive: false,
      courses: [
        Course(
          code: "CENG101",
          name: "Programlama Temelleri",
          credit: 4,
          vize: 80,
          finalNotu: 90,
          harfKesen: "BA",
        ),
        Course(
          code: "MATH101",
          name: "Matematik I",
          credit: 4,
          vize: 70,
          finalNotu: 80,
          harfKesen: "BB",
        ),
        Course(
          code: "PHYS101",
          name: "Fizik I",
          credit: 3,
          vize: 60,
          finalNotu: 65,
          harfKesen: "CB",
        ),
      ],
    ),
    Semester(
      name: "2. Yarıyıl (Bahar)",
      isActive: false,
      courses: [
        Course(
          code: "CENG102",
          name: "Nesne Yönelimli Programlama",
          credit: 4,
          vize: 85,
          finalNotu: 90,
          harfKesen: "AA",
        ),
        Course(
          code: "MATH102",
          name: "Matematik II",
          credit: 4,
          vize: 30,
          finalNotu: 40,
          harfKesen: "FF",
        ),
        Course(
          code: "MATH104",
          name: "Lineer Cebir",
          credit: 3,
          vize: 75,
          finalNotu: 80,
          harfKesen: "BB",
        ),
      ],
    ),
    Semester(
      name: "3. Yarıyıl (Güz)",
      isActive: false,
      courses: [
        Course(
          code: "CENG201",
          name: "Veri Yapıları",
          credit: 4,
          vize: 90,
          finalNotu: 95,
          harfKesen: "AA",
        ),
        Course(
          code: "CENG203",
          name: "Lojik Devreler",
          credit: 3,
          vize: 70,
          finalNotu: 80,
          harfKesen: "BB",
        ),
      ],
    ),
    Semester(
      name: "4. Yarıyıl (Bahar)",
      isActive: true,
      courses: [
        Course(
          code: "CENG202",
          name: "Mobil Programlama",
          credit: 4,
          vize: 85,
          finalNotu: 90,
        ),
        Course(
          code: "CENG204",
          name: "Veritabanı Yönetimi",
          credit: 4,
          vize: 65,
          finalNotu: 75,
        ),
        Course(
          code: "MATH202",
          name: "Ayrık Matematik",
          credit: 3,
          vize: 45,
          finalNotu: 50,
        ),
        Course(
          code: "MATH102",
          name: "Matematik II (Alttan)",
          credit: 4,
          vize: 70,
          finalNotu: 0,
        ),
      ],
    ),
  ];

  final List<Announcement> _duyurular = [
    Announcement(
      id: "1",
      title: "Bahar Dönemi Finalleri",
      sender: "Öğrenci İşleri",
      date: "16 May",
      content: "4. Yarıyıl finalleri haftaya başlıyor.",
      isRead: false,
    ),
    Announcement(
      id: "2",
      title: "Derslik Değişikliği",
      sender: "Dr. A. Veli",
      date: "15 May",
      content: "Mobil Programlama dersi Lab-1'de yapılacaktır.",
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
      const DanismanBilgileriSayfasi(), // 1
      const DersSecimiSayfasi(), // 2
      NotBilgisiSayfasi(
        tumDonemler: _tumDonemler,
        ogrenciAd: widget.ogrenciAd,
        ogrenciNo: widget.ogrenciNo,
      ), // 3
      TranskriptSayfasi(tumDonemler: _tumDonemler), // 4
      TranskriptSenaryosuSayfasi(
        aktifDonem: _tumDonemler.lastWhere((d) => d.isActive),
      ), // 5
      MufredatDurumSayfasi(tumDonemler: _tumDonemler), // 6
      const DevamsizlikSayfasi(), // 7
      const MezuniyetIlerlemeSayfasi(), // 8
      const DersProgramiSayfasi(), // 9
      const SinavTakvimiSayfasi(), // 10
      const AkademikTakvimSayfasi(), // 11
      const StajIslemleriSayfasi(), // 12
      const HarcBilgileriSayfasi(), // 13
      const BelgeTalebiSayfasi(), // 14
      KampusKartSayfasi(
        ogrenciAd: widget.ogrenciAd,
        ogrenciNo: widget.ogrenciNo,
      ), // 15
      DuyurularSayfasi(
        duyurular: _duyurular,
        onUpdate: () => setState(() {}),
      ), // 16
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
      "Ders Programı",
      "Sınav Takvimi",
      "Akademik Takvim",
      "Staj İşlemleri & Başvuru",
      "Harç Bilgileri",
      "Diğer Belgeler",
      "Kampüs Kart",
      "Genel Duyurular",
    ];

    bool isGenelExpanded = [9, 10, 11, 12, 15, 16].contains(_secilenSayfa);
    bool isDersExpanded = [2, 3, 4, 5, 6, 7, 8].contains(_secilenSayfa);
    bool isFinansExpanded = [13, 14].contains(_secilenSayfa);

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            sayfaBasliklari[_secilenSayfa],
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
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
                onPressed: () => setState(() => _secilenSayfa = 16),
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
            _buildDrawerItem(
              Icons.supervised_user_circle_outlined,
              "Danışman Bilgileri",
              1,
              isDark,
              isSubItem: false,
            ),
            const Divider(),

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
                    2,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.assessment_outlined,
                    "Not Listesi",
                    3,
                    isDark,
                  ),
                  _buildDrawerItem(Icons.timeline, "Transkript", 4, isDark),
                  _buildDrawerItem(
                    Icons.science_outlined,
                    "Transkript Senaryosu",
                    5,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.schema_outlined,
                    "Müfredat Durum",
                    6,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.rule_outlined,
                    "Devamsızlık Durumu",
                    7,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.grade_outlined,
                    "Mezuniyet İlerleme",
                    8,
                    isDark,
                  ),
                ],
              ),
            ),

            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: isGenelExpanded,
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
                    9,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.timer_outlined,
                    "Sınav Takvimi",
                    10,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.date_range,
                    "Akademik Takvim",
                    11,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.work_outline,
                    "Staj İşlemleri",
                    12,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.credit_card,
                    "Kampüs Kart",
                    15,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.campaign_outlined,
                    "Genel Duyurular",
                    16,
                    isDark,
                    badgeCount: okunmamisSayisi,
                  ),
                ],
              ),
            ),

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
                    13,
                    isDark,
                  ),
                  _buildDrawerItem(
                    Icons.description_outlined,
                    "Diğer Belgeler",
                    14,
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

// --- EKRAN WIDGETLARI ---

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
          _buildInfoCard(context, "Akademik Bilgiler", [
            _buildInfoRow("Fakülte", "Mühendislik Fakültesi"),
            _buildInfoRow("Bölüm", "Bilgisayar Mühendisliği"),
            _buildInfoRow("Sınıf", "2. Sınıf"),
          ]),
          const SizedBox(height: 16),
          _buildInfoCard(context, "İletişim Bilgileri", [
            _buildInfoRow("E-Posta", "$ogrenciNo@kampus.edu.tr"),
            _buildInfoRow("Telefon", "+90 555 123 4567"),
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

// 2. DERS SEÇİMİ (KAYIT) - 5. DÖNEM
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
      name: "İşletim Sistemleri",
      akts: 6,
      isCompulsory: true,
      instructor: "Dr. C. Özkan",
      isSelected: true,
    ),
    SelectableCourse(
      code: "CENG303",
      name: "Mikroişlemciler",
      akts: 6,
      isCompulsory: true,
      instructor: "Prof. M. Demir",
      isSelected: true,
    ),
    SelectableCourse(
      code: "CENG305",
      name: "Yazılım Mühendisliği",
      akts: 5,
      isCompulsory: true,
      instructor: "Doç. Dr. A. Yılmaz",
      isSelected: true,
    ),
    SelectableCourse(
      code: "ELEC301",
      name: "Yapay Zekaya Giriş (Seç)",
      akts: 5,
      isCompulsory: false,
      instructor: "Prof. E. Kaya",
      isSelected: false,
    ),
    SelectableCourse(
      code: "ELEC303",
      name: "Siber Güvenlik (Seç)",
      akts: 5,
      isCompulsory: false,
      instructor: "Dr. B. Şahin",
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

// 3. NOT LİSTESİ (DÖNEM SEÇİCİLİ)
class NotBilgisiSayfasi extends StatefulWidget {
  final List<Semester> tumDonemler;
  final String ogrenciAd;
  final String ogrenciNo;
  const NotBilgisiSayfasi({
    super.key,
    required this.tumDonemler,
    required this.ogrenciAd,
    required this.ogrenciNo,
  });
  @override
  State<NotBilgisiSayfasi> createState() => _NotBilgisiSayfasiState();
}

class _NotBilgisiSayfasiState extends State<NotBilgisiSayfasi> {
  late Semester _seciliDonem;
  @override
  void initState() {
    super.initState();
    _seciliDonem = widget.tumDonemler.firstWhere(
      (d) => d.isActive,
      orElse: () => widget.tumDonemler.last,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFF0284C7),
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
                          color: isDark
                              ? const Color(0xFF0F172A)
                              : Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButton<Semester>(
                          value: _seciliDonem,
                          dropdownColor: isDark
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
                          items: widget.tumDonemler.map((Semester s) {
                            return DropdownMenuItem<Semester>(
                              value: s,
                              child: Text(s.name),
                            );
                          }).toList(),
                          onChanged: (nv) {
                            if (nv != null)
                              setState(() {
                                _seciliDonem = nv;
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
              itemCount: _seciliDonem.courses.length,
              itemBuilder: (context, index) {
                final ders = _seciliDonem.courses[index];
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
                                "${ders.code} - ${ders.name}",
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
                            _buildInfoBadge(
                              context,
                              "Kredi",
                              "${ders.credit}",
                              isDark,
                            ),
                            _buildInfoBadge(
                              context,
                              "Vize",
                              ders.vize == 0
                                  ? "-"
                                  : ders.vize.toStringAsFixed(0),
                              isDark,
                            ),
                            _buildInfoBadge(
                              context,
                              "Final",
                              ders.finalNotu == 0
                                  ? "-"
                                  : ders.finalNotu.toStringAsFixed(0),
                              isDark,
                            ),
                            _buildInfoBadge(
                              context,
                              "Ortalama",
                              ders.vize == 0
                                  ? "-"
                                  : ders.ortalama.toStringAsFixed(1),
                              isDark,
                              isHighlight: true,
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

  Widget _buildInfoBadge(
    BuildContext context,
    String label,
    String value,
    bool isDark, {
    bool isHighlight = false,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey : Colors.grey[600],
          ),
        ),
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

// 4. TRANSKRİPT
class TranskriptSayfasi extends StatelessWidget {
  final List<Semester> tumDonemler;
  const TranskriptSayfasi({super.key, required this.tumDonemler});
  @override
  Widget build(BuildContext context) {
    double toplamPuan = 0;
    int toplamKredi = 0;
    for (var d in tumDonemler) {
      for (var c in d.courses) {
        if (c.harfNotu != '-') {
          toplamPuan += c.katsayi * c.credit;
          toplamKredi += c.credit;
        }
      }
    }
    double cgpa = toplamKredi == 0 ? 0.0 : toplamPuan / toplamKredi;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                        color: isDark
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
                bool guncelMi = donem.isActive;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        donem.donemOrtalamasi.toStringAsFixed(2),
                        style: TextStyle(
                          color: guncelMi
                              ? Theme.of(context).colorScheme.primary
                              : (isDark ? Colors.white70 : Colors.black87),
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
                              : (isDark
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
                          donem.name.replaceFirst(" ", "\n"),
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
                initiallyExpanded: donem.isActive,
                shape: const Border(),
                iconColor: Theme.of(context).colorScheme.primary,
                title: Text(
                  donem.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Dönem Ortalaması: ${donem.donemOrtalamasi.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: isDark ? const Color(0xFF4ADE80) : Colors.green[700],
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: donem.courses
                    .map(
                      (ders) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 0,
                        ),
                        title: Text(
                          "${ders.code} - ${ders.name}",
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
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
  final Semester aktifDonem;
  const TranskriptSenaryosuSayfasi({super.key, required this.aktifDonem});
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
    for (var ders in widget.aktifDonem.courses) {
      beklenenNotlar[ders.name] = ders.harfNotu == '-' ? 'CC' : ders.harfNotu;
    }
  }

  double get yeniGNOHesapla {
    double toplamPuan = mevcutGNO * tamamlananKredi;
    int toplamYeniKredi = tamamlananKredi;
    for (var ders in widget.aktifDonem.courses) {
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
          child: const Text(
            "AGNO Senaryo Hesaplayıcısı (Aktif Dönem)",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.aktifDonem.courses.length,
            itemBuilder: (context, index) {
              final ders = widget.aktifDonem.courses[index];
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
                  trailing: DropdownButton<String>(
                    value: beklenenNotlar[ders.name],
                    dropdownColor: Theme.of(context).cardColor,
                    items:
                        ['AA', 'BA', 'BB', 'CB', 'CC', 'DC', 'DD', 'FD', 'FF']
                            .map(
                              (v) => DropdownMenuItem(value: v, child: Text(v)),
                            )
                            .toList(),
                    onChanged: (val) {
                      if (val != null)
                        setState(() => beklenenNotlar[ders.name] = val);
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

// 6. MÜFREDAT DURUM (MERKEZİ VERİ)
class MufredatDurumSayfasi extends StatelessWidget {
  final List<Semester> tumDonemler;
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
              donem.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            initiallyExpanded: donem.isActive,
            children: donem.courses.map((ders) {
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
                  "${ders.code} - ${ders.name}",
                  style: const TextStyle(fontSize: 14),
                ),
                subtitle: Text(
                  "AKTS: ${ders.credit}",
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
                child: _buildMiniProgress(
                  context,
                  "Zorunlu Ders",
                  90,
                  150,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMiniProgress(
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

  Widget _buildMiniProgress(
    BuildContext context,
    String title,
    int current,
    int total,
    Color color,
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
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: current / total,
            color: color,
            backgroundColor: Colors.grey[300],
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Text(
            "$current / $total AKTS",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// 9. DERS PROGRAMI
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

// 10. SINAV TAKVİMİ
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

// 11. AKADEMİK TAKVİM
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
        final item = takvim[index];
        IconData ikon;
        Color renk;
        if (item["tip"] == "tatil") {
          ikon = Icons.beach_access;
          renk = Colors.redAccent;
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

// 12. STAJ İŞLEMLERİ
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

// 13. HARÇ BİLGİLERİ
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

// 14. DİĞER BELGELER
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

// 15. KAMPÜS KART VE YEMEKHANE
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
              builder: (context, value, child) {
                return Column(
                  children: [
                    LinearProgressIndicator(
                      value: value / 30,
                      backgroundColor: Colors.grey[300],
                      color: value > 10 ? Colors.green : Colors.red,
                      minHeight: 10,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Karekod ${value.toInt()} saniye içinde yenilenecek",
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                  color: isDark ? Colors.grey : Colors.grey[700],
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
                _buildYemekSatiri(
                  Icons.soup_kitchen,
                  "Mercimek Çorbası",
                  "Başlangıç",
                  isDark,
                ),
                const Divider(height: 1),
                _buildYemekSatiri(
                  Icons.set_meal,
                  "Orman Kebabı",
                  "Ana Yemek",
                  isDark,
                ),
                const Divider(height: 1),
                _buildYemekSatiri(
                  Icons.rice_bowl,
                  "Tereyağlı Pirinç Pilavı",
                  "Yardımcı Yemek",
                  isDark,
                ),
                const Divider(height: 1),
                _buildYemekSatiri(
                  Icons.apple,
                  "Mevsim Meyveleri",
                  "Tatlı / Meyve",
                  isDark,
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
                          color: isDark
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

  Widget _buildYemekSatiri(
    IconData icon,
    String yemekAdi,
    String tur,
    bool isDark,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: isDark ? Colors.white70 : Colors.black87),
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

// 16. DUYURULAR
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
