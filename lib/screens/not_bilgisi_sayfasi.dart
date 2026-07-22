import 'package:flutter/material.dart';
import '../models/donem.dart';

class NotBilgisiSayfasi extends StatefulWidget {
  final List<Donem> tumDonemler;
  final String ogrenciAd;
  final String ogrenciNo;
  const NotBilgisiSayfasi({
    super.key,
    required this.tumDonemler,
    required this.ogrenciAd,
    required this.ogrenciNo,
  });
  @override
  State<NotBilgisiSayfasi> createState() => _NotBilgisiSayfasiDurumu();
}

class _NotBilgisiSayfasiDurumu extends State<NotBilgisiSayfasi> {
  Donem? _seciliDonem;
  @override
  void initState() {
    super.initState();
    _seciliDonem = _varsayilanDonemiBul();
  }

  @override
  void didUpdateWidget(covariant NotBilgisiSayfasi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tumDonemler != widget.tumDonemler) {
      _seciliDonem = _varsayilanDonemiBul();
    }
  }

  Donem? _varsayilanDonemiBul() {
    if (widget.tumDonemler.isEmpty) return null;
    return widget.tumDonemler.lastWhere(
      (donem) => donem.aktifMi,
      orElse: () => widget.tumDonemler.last,
    );
  }

  @override
  Widget build(BuildContext context) {
    final karanlikModMu = Theme.of(context).brightness == Brightness.dark;
    final seciliDonem = _seciliDonem;
    if (seciliDonem == null) {
      return const Center(
        child: Text('Bu öğrenciye ait not kaydı bulunamadı.'),
      );
    }
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: karanlikModMu
                  ? const Color(0xFF1E293B)
                  : const Color(0xFF0284C7),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SOL TARAF: Expanded ile sarmalandı ki sağdaki kutuyla çarpışıp taşma yapmasın!
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.ogrenciAd,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "No: ${widget.ogrenciNo}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: karanlikModMu
                              ? const Color(0xFF0F172A)
                              : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButton<Donem>(
                          value: seciliDonem,
                          dropdownColor: karanlikModMu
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
                            fontSize: 13,
                          ),
                          items: widget.tumDonemler.map((Donem d) {
                            return DropdownMenuItem<Donem>(
                              value: d,
                              child: Text(d.ad),
                            );
                          }).toList(),
                          onChanged: (yeniDonem) {
                            if (yeniDonem != null) {
                              setState(() {
                                _seciliDonem = yeniDonem;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // SAĞ TARAF: Dönem Ortalaması Kutusu
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: seciliDonem.donemOrtalamasi >= 2.0
                        ? const Color(0xFF065F46)
                        : const Color(0xFF7F1D1D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: seciliDonem.donemOrtalamasi >= 2.0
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
                        seciliDonem.donemOrtalamasi.toStringAsFixed(2),
                        style: const TextStyle(
                          fontSize: 22,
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
              itemCount: seciliDonem.dersler.length,
              itemBuilder: (context, index) {
                final ders = seciliDonem.dersler[index];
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
                                "${ders.kod} - ${ders.ad}",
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
                                    ? Colors.green.withValues(alpha: 0.2)
                                    : Colors.red.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                ders.harfNotu,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: ders.gectiMi
                                      ? (karanlikModMu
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
                            _bilgiRozetiOlustur(
                              context,
                              "Kredi",
                              "${ders.kredi}",
                              karanlikModMu,
                            ),
                            _bilgiRozetiOlustur(
                              context,
                              "Vize",
                              ders.vize == 0
                                  ? "-"
                                  : ders.vize.toStringAsFixed(0),
                              karanlikModMu,
                            ),
                            _bilgiRozetiOlustur(
                              context,
                              "Final",
                              ders.finalNotu == 0
                                  ? "-"
                                  : ders.finalNotu.toStringAsFixed(0),
                              karanlikModMu,
                            ),
                            _bilgiRozetiOlustur(
                              context,
                              "Ortalama",
                              ders.vize == 0
                                  ? "-"
                                  : ders.ortalama.toStringAsFixed(1),
                              karanlikModMu,
                              vurguluMu: true,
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

  Widget _bilgiRozetiOlustur(
    BuildContext context,
    String etiket,
    String deger,
    bool karanlikModMu, {
    bool vurguluMu = false,
  }) {
    return Column(
      children: [
        Text(
          etiket,
          style: TextStyle(
            fontSize: 12,
            color: karanlikModMu ? Colors.grey : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          deger,
          style: TextStyle(
            fontSize: 15,
            fontWeight: vurguluMu ? FontWeight.bold : FontWeight.w500,
            color: vurguluMu ? Theme.of(context).colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}
