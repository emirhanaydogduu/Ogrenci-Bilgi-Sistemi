import 'package:flutter/material.dart';
import '../models/akademik_takvim.dart';

class AkademikTakvimSayfasi extends StatelessWidget {
  final List<AkademikTakvim> takvim;

  const AkademikTakvimSayfasi({super.key, required this.takvim});

  @override
  Widget build(BuildContext context) {
    if (takvim.isEmpty) {
      return const Center(child: Text('Akademik takvim kaydı bulunamadı.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: takvim.length,
      itemBuilder: (context, index) {
        final eleman = takvim[index];

        IconData ikon;
        Color renk;

        switch (eleman.tip) {
          case 'tatil':
            ikon = Icons.beach_access;
            renk = Colors.redAccent;
            break;

          case 'kayit':
            ikon = Icons.app_registration;
            renk = Colors.green;
            break;

          case 'sinav':
            ikon = Icons.edit_calendar;
            renk = Colors.orange;
            break;

          case 'son_tarih':
            ikon = Icons.warning_amber;
            renk = Colors.deepOrange;
            break;

          default:
            ikon = Icons.menu_book;
            renk = Theme.of(context).colorScheme.primary;
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: renk.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(ikon, color: renk),
            ),
            title: Text(
              eleman.olay,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              tarihiFormatla(eleman.tarih),
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  String tarihiFormatla(DateTime tarih) {
    const aylar = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];

    return '${tarih.day} ${aylar[tarih.month - 1]} ${tarih.year}';
  }
}
