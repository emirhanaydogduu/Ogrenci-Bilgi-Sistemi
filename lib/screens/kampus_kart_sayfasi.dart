import 'package:flutter/material.dart';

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
                        color: Colors.white.withValues(alpha: 0.8),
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
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.15),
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
