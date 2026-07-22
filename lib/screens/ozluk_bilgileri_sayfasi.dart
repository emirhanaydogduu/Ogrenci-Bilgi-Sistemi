import 'package:flutter/material.dart';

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
