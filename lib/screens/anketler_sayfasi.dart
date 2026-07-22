import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/anket.dart';
import '../providers/obs_saglayici.dart';

class AnketlerSayfasi extends StatelessWidget {
  const AnketlerSayfasi({super.key});

  void _anketDoldurmaPenceresiAc(
    BuildContext context,
    Anket anket,
    ObsSaglayici saglayici,
  ) {
    int yildizDers = 0;
    int yildizHoca = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${anket.dersKodu} Değerlendirmesi",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      anket.dersAdi,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Öğretim Elemanı: ${anket.hocaAdi}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const Divider(height: 32),
                    const Text(
                      "1. Dersin işlenişi ve materyal kalitesi nasıldı?",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < yildizDers ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 36,
                          ),
                          onPressed: () =>
                              setModalState(() => yildizDers = index + 1),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "2. Öğretim elemanının derse ilgisi ve hakimiyeti nasıldı?",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < yildizHoca ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 36,
                          ),
                          onPressed: () =>
                              setModalState(() => yildizHoca = index + 1),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Görüş ve Önerileriniz (İsteğe Bağlı)",
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).cardColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: (yildizDers > 0 && yildizHoca > 0)
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: (yildizDers > 0 && yildizHoca > 0)
                            ? () {
                                saglayici.anketTamamla(anket.id);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Değerlendirmeniz başarıyla kaydedildi. Teşekkürler!",
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            : null,
                        child: const Text(
                          "ANKETİ GÖNDER",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ObsSaglayici>(
      builder: (context, saglayici, child) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: saglayici.anketler.length,
          itemBuilder: (context, index) {
            final anket = saglayici.anketler[index];
            final karanlikModMu =
                Theme.of(context).brightness == Brightness.dark;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: anket.tamamlandiMi
                      ? Colors.transparent
                      : Theme.of(context).colorScheme.primary,
                  width: 1,
                ),
              ),
              color: anket.tamamlandiMi
                  ? (karanlikModMu
                        ? const Color(0xFF0F172A).withValues(alpha: 0.5)
                        : Colors.grey[200])
                  : Theme.of(context).cardColor,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Icon(
                  anket.tamamlandiMi
                      ? Icons.check_circle
                      : Icons.pending_actions,
                  color: anket.tamamlandiMi ? Colors.green : Colors.orange,
                  size: 36,
                ),
                title: Text(
                  "${anket.dersKodu} - ${anket.dersAdi}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Hoca: ${anket.hocaAdi}"),
                trailing: anket.tamamlandiMi
                    ? const Text(
                        "Tamamlandı",
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                        ),
                        onPressed: () => _anketDoldurmaPenceresiAc(
                          context,
                          anket,
                          saglayici,
                        ),
                        child: const Text(
                          "Doldur",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}
