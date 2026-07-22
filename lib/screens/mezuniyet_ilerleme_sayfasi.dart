import 'package:flutter/material.dart';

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
                child: _miniIlerlemeOlustur(
                  context,
                  "Zorunlu Ders",
                  90,
                  150,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _miniIlerlemeOlustur(
                  context,
                  "Seçmeli Ders",
                  30,
                  90,
                  Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniIlerlemeOlustur(
    BuildContext context,
    String baslik,
    int guncel,
    int toplam,
    Color renk,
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
            baslik,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: guncel / toplam,
            color: renk,
            backgroundColor: Colors.grey[300],
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Text(
            "$guncel / $toplam AKTS",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
