import 'package:flutter/material.dart';

class SinavTakvimiSayfasi extends StatelessWidget {
  const SinavTakvimiSayfasi({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            title: Text("CENG202 - Mobil Prog. (Final)"),
            subtitle: Text("18 Mayıs 2026 - Amfi A"),
            trailing: Text(
              "YAKLAŞIYOR",
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ),
      ],
    );
  }
}
