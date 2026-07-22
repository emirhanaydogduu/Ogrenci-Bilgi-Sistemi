import 'package:flutter/material.dart';

class BelgeTalebiSayfasi extends StatelessWidget {
  const BelgeTalebiSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.description, color: Colors.blue),
              title: const Text("Öğrenci Belgesi"),
              subtitle: const Text("Durum: Hazır"),
              trailing: const Icon(Icons.download, color: Colors.green),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text("Yeni Talep"),
      ),
    );
  }
}
