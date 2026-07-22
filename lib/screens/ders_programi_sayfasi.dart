import 'package:flutter/material.dart';

class DersProgramiSayfasi extends StatelessWidget {
  const DersProgramiSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.access_time),
            title: Text("CENG202 - Mobil Programlama"),
            subtitle: Text("Pzt 09:00 - Lab 3"),
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(Icons.access_time),
            title: Text("CENG204 - Veritabanı Yönetimi"),
            subtitle: Text("Çar 09:00 - Amfi B"),
          ),
        ),
      ],
    );
  }
}
