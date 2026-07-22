import 'package:flutter/material.dart';
import '../models/donem.dart';

class TranskriptSayfasi extends StatelessWidget {
  final List<Donem> tumDonemler;
  final double genelNotOrtalamasi;
  final int toplamKredi;

  const TranskriptSayfasi({
    super.key,
    required this.tumDonemler,
    required this.genelNotOrtalamasi,
    required this.toplamKredi,
  });
  @override
  Widget build(BuildContext context) {
    if (tumDonemler.isEmpty) {
      return const Center(
        child: Text('Transkript için not kaydı bulunamadı.'),
      );
    }
    final cgpa = genelNotOrtalamasi;
    final karanlikModMu = Theme.of(context).brightness == Brightness.dark;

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
                      "$toplamKredi kredi üzerinden",
                      style: TextStyle(
                        color: karanlikModMu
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
                bool guncelMi = donem.aktifMi;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        donem.donemOrtalamasi.toStringAsFixed(2),
                        style: TextStyle(
                          color: guncelMi
                              ? Theme.of(context).colorScheme.primary
                              : (karanlikModMu
                                    ? Colors.white70
                                    : Colors.black87),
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
                              : (karanlikModMu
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
                          donem.ad.replaceFirst(" ", "\n"),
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
                initiallyExpanded: donem.aktifMi,
                shape: const Border(),
                iconColor: Theme.of(context).colorScheme.primary,
                title: Text(
                  donem.ad,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "Dönem Ortalaması: ${donem.donemOrtalamasi.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: karanlikModMu
                        ? const Color(0xFF4ADE80)
                        : Colors.green[700],
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: donem.dersler
                    .map(
                      (ders) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 0,
                        ),
                        title: Text(
                          "${ders.kod} - ${ders.ad}",
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: karanlikModMu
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
