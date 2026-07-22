import 'package:flutter/material.dart';
import '../models/secilebilir_ders.dart';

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
                      "👤 ${ders.ogretimElemani}    |    🎖️ ${ders.akts} AKTS",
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
