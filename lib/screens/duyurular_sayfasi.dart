import 'package:flutter/material.dart';
import '../models/duyuru.dart';

class DuyurularSayfasi extends StatelessWidget {
  final List<Duyuru> duyurular;
  final VoidCallback sayfayiGuncelle;
  const DuyurularSayfasi({
    super.key,
    required this.duyurular,
    required this.sayfayiGuncelle,
  });
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: duyurular.length,
      itemBuilder: (context, index) {
        final duyuru = duyurular[index];
        return Card(
          child: ListTile(
            title: Text(
              duyuru.baslik,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(duyuru.icerik),
            onTap: () {
              duyuru.okunduMu = true;
              sayfayiGuncelle();
            },
          ),
        );
      },
    );
  }
}
