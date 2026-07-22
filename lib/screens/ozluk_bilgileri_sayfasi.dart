import 'package:flutter/material.dart';
import '../models/ogrenci_profil.dart';

class OzlukBilgileriSayfasi extends StatelessWidget {
  final OgrenciProfil profil;
  const OzlukBilgileriSayfasi({super.key, required this.profil});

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
            ).colorScheme.primary.withValues(alpha: 0.2),
            backgroundImage:
                profil.fotografUrl != null && profil.fotografUrl!.isNotEmpty
                ? NetworkImage(profil.fotografUrl!)
                : null,
            child: profil.fotografUrl == null || profil.fotografUrl!.isEmpty
                ? Icon(
                    Icons.person,
                    size: 80,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            profil.adSoyad,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            profil.ogrenciNo,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          _bilgiKartiOlustur(context, "Akademik Bilgiler", [
            _bilgiSatiriOlustur("Fakülte", profil.fakulte),
            _bilgiSatiriOlustur("Bölüm", profil.bolum),
            _bilgiSatiriOlustur("Program", profil.program),
            _bilgiSatiriOlustur(
              "Sınıf",
              profil.sinif > 0 ? "${profil.sinif}. Sınıf" : "Belirtilmedi",
            ),
            _bilgiSatiriOlustur(
              "Kayıt Yılı",
              profil.kayitYili?.toString() ?? "Belirtilmedi",
            ),
            _bilgiSatiriOlustur("Durum", profil.ogrenimDurumu),
          ]),
          const SizedBox(height: 16),
          _bilgiKartiOlustur(context, "Kişisel Bilgiler", [
            _bilgiSatiriOlustur("T.C. Kimlik No", profil.tcKimlikNo),
            _bilgiSatiriOlustur("Doğum Tarihi", _tarihYaz(profil.dogumTarihi)),
          ]),
          const SizedBox(height: 16),
          _bilgiKartiOlustur(context, "İletişim Bilgileri", [
            _bilgiSatiriOlustur("E-Posta", profil.email),
            _bilgiSatiriOlustur("Telefon", profil.telefon),
          ]),
        ],
      ),
    );
  }

  String _tarihYaz(DateTime? tarih) {
    if (tarih == null) return 'Belirtilmedi';
    return '${tarih.day.toString().padLeft(2, '0')}.${tarih.month.toString().padLeft(2, '0')}.${tarih.year}';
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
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
