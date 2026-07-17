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
    Course(name: "Mobil Programlama", credit: 4, vize: 85, finalNotu: 90),
    Course(name: "Veri Yapıları", credit: 4, vize: 65, finalNotu: 75),
    Course(name: "Veritabanı", credit: 3, vize: 45, finalNotu: 50),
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
      const DanismanBilgileriSayfasi(), // 1 - YENİ
      const DersSecimiSayfasi(), // 2
      NotBilgisiSayfasi(
        dersler: _dersler,
        ogrenciAd: widget.ogrenciAd,
        ogrenciNo: widget.ogrenciNo,
      ), // 3
      const TranskriptSayfasi(), // 4
      TranskriptSenaryosuSayfasi(dersler: _dersler), // 5
      const MufredatDurumSayfasi(), // 6
      const DevamsizlikSayfasi(), // 7
      const MezuniyetIlerlemeSayfasi(), // 8 - YENİ
      const DersProgramiSayfasi(), // 9
      const SinavTakvimiSayfasi(), // 10
      const AkademikTakvimSayfasi(), // 11
      const StajIslemleriSayfasi(), // 12 - YENİ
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
      "Mezuniyet İlerleme Durumu",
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
          Text(ogrenciNo, style: TextStyle(fontSize: 16, color: Colors.grey)),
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

// 1. DANIŞMAN BİLGİLERİ (YENİ EKLENDİ)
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
                  const CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(
                      "https://via.placeholder.com/150",
                    ),
                  ), // Placeholder resim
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.mail),
                  label: const Text("Mail Gönder"),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {},
                  icon: const Icon(Icons.calendar_month),
                  label: const Text("Randevu Al"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// 2. DERS SEÇİMİ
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
                      Text(
                        "$akts / $maxAkts",
                        style: TextStyle(
                          color: limitAsildi
                              ? Colors.redAccent
                              : Theme.of(context).colorScheme.primary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    child: Text(
                      advisorStatus,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.primary,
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
                child: CheckboxListTile(
                  activeColor: Theme.of(context).colorScheme.primary,
                  enabled: !isSubmitted && !advisorStatus.contains("✅"),
                  value: ders.isSelected,
                  onChanged: (val) {
                    setState(() {
                      ders.isSelected = val ?? false;
                    });
                  },
                  title: Text(
                    "${ders.code} - ${ders.name}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    "🎖️ ${ders.akts} AKTS",
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              );
            },
          ),
        ),
        if (!isSubmitted)
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                onPressed: limitAsildi || akts == 0 ? null : _danismanaGonder,
                icon: const Icon(Icons.send, color: Colors.white),
                label: const Text(
                  "DANIŞMANA GÖNDER",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// 3. NOT LİSTESİ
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
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: dersler.length,
      itemBuilder: (context, index) {
        final ders = dersler[index];
        return Card(
          child: ListTile(
            title: Text(
              ders.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "Vize: ${ders.vize} | Final: ${ders.finalNotu} | Ort: ${ders.ortalama.toStringAsFixed(1)}",
            ),
            trailing: CircleAvatar(
              backgroundColor: ders.gectiMi ? Colors.green : Colors.red,
              child: Text(
                ders.harfNotu,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// 4. TRANSKRİPT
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
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: donemler.length,
      itemBuilder: (context, index) => Card(
        child: ExpansionTile(
          title: Text(
            donemler[index].name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text("Dönem Ort: ${donemler[index].agno}"),
          children: donemler[index].courses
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
    );
  }
}

// 5. TRANSKRİPT SENARYOSU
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
  @override
  void initState() {
    super.initState();
    for (var ders in widget.dersler) {
      beklenenNotlar[ders.name] = ders.harfNotu;
    }
  }

  @override
  Widget build(BuildContext context) {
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

// 6. MÜFREDAT DURUM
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
            ],
          ),
        ),
      ],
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

// 8. MEZUNİYET İLERLEME DURUMU (YENİ EKLENDİ)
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
                  "Zorunlu Dersler",
                  90,
                  150,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMiniProgress(
                  context,
                  "Seçmeli Dersler",
                  30,
                  90,
                  Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 32,
              ),
              title: const Text(
                "Mezuniyet Koşulları",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text("AGNO >= 2.00 ve 240 AKTS tamamlanmalı."),
            ),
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
            title: Text("Mobil Programlama"),
            subtitle: Text("Pzt 09:00 - Lab 3"),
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
            title: Text("Mobil Programlama - Final"),
            subtitle: Text("18 Temmuz 2026 - Amfi A"),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text("Güz Yarıyılı Ders Kayıtları"),
            subtitle: Text("15 Eylül 2026"),
          ),
        ),
      ],
    );
  }
}

// 12. STAJ İŞLEMLERİ (YENİ EKLENDİ)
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
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.pending_actions,
                color: Colors.orange,
                size: 36,
              ),
              title: const Text(
                "Yaz Stajı II (Yazılım)",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text("Süre: 20 İş Günü\nKurum: Henüz Girilmedi"),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "Başvuru Bekliyor",
                  style: TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Staj Başvuru Formu Açılıyor...")),
          );
        },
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.description, color: Colors.blue),
            title: Text("Öğrenci Belgesi"),
            subtitle: Text("Durum: E-İmzalı Hazır"),
            trailing: Icon(Icons.download, color: Colors.green),
          ),
        ),
      ],
    );
  }
}

// 15. KAMPÜS KART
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text("Kampüs Kart Bakiye"),
            trailing: Text(
              "145.50 TL",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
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
