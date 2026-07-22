import 'package:flutter/material.dart';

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
