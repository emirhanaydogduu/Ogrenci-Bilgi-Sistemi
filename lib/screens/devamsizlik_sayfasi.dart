import 'package:flutter/material.dart';
import '../models/devamsizlik.dart';

class DevamsizlikSayfasi extends StatelessWidget {
  final List<Devamsizlik> devamsizliklar;

  const DevamsizlikSayfasi({super.key, required this.devamsizliklar});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text("CENG202 - Mobil Programlama"),
            subtitle: Text("Kaçırılan: 8 / 16 Saat"),
            trailing: Text(
              "DEVAMLI",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Card(
          child: ListTile(
            title: Text("CENG204 - Veritabanı Yönetimi"),
            subtitle: Text("Kaçırılan: 18 / 16 Saat"),
            trailing: Text(
              "DEVAMSIZ",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}
