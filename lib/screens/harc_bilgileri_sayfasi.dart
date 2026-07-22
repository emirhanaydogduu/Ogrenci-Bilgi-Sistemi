import 'package:flutter/material.dart';

class HarcBilgileriSayfasi extends StatelessWidget {
  const HarcBilgileriSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.payment, color: Colors.red),
            title: Text("Aktif Dönem Borcu"),
            trailing: Text(
              "1.250,00 TL",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ),
      ],
    );
  }
}
