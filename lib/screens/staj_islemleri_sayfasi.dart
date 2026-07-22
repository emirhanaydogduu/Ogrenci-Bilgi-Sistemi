import 'package:flutter/material.dart';

class StajIslemleriSayfasi extends StatelessWidget {
  const StajIslemleriSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Zorunlu Staj Durumu",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 36,
              ),
              title: const Text(
                "Yaz Stajı I (Donanım)",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text("Süre: 20 İş Günü\nKurum: Arçelik A.Ş."),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "Tamamlandı",
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text("Yeni Staj Başvurusu"),
      ),
    );
  }
}
