import 'package:flutter/material.dart';

class DanismanBilgileriSayfasi extends StatelessWidget {
  const DanismanBilgileriSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.2),
                    child: Icon(
                      Icons.person_pin_rounded,
                      size: 60,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Doç. Dr. Ayşe Yılmaz",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "Akademik Danışman",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  ListTile(
                    leading: Icon(
                      Icons.email,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text("E-Posta"),
                    subtitle: const Text("ayse.yilmaz@kampus.edu.tr"),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.room,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text("Ofis"),
                    subtitle: const Text("Mühendislik Fak. Kat 3 / Oda: 305"),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.access_time,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text("Görüşme Saatleri"),
                    subtitle: const Text(
                      "Pazartesi 13:00 - 15:00\nCuma 10:00 - 12:00",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
