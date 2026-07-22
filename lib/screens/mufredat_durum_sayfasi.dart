import 'package:flutter/material.dart';
import '../models/donem.dart';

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
                    color: statusColor.withValues(alpha: 0.2),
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
