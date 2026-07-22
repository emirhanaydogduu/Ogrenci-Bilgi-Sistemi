import 'package:flutter/material.dart';
import '../models/duyuru.dart';

class DuyurularSayfasi extends StatelessWidget {
  final List<Duyuru> duyurular;
  final Future<void> Function(int duyuruId) okunduIsaretle;

  const DuyurularSayfasi({
    super.key,
    required this.duyurular,
    required this.okunduIsaretle,
  });

  @override
  Widget build(BuildContext context) {
    if (duyurular.isEmpty) {
      return const Center(child: Text('Henüz duyuru bulunmuyor.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: duyurular.length,
      itemBuilder: (context, index) {
        final duyuru = duyurular[index];
        final tarih =
            '${duyuru.tarih.day.toString().padLeft(2, '0')}.${duyuru.tarih.month.toString().padLeft(2, '0')}.${duyuru.tarih.year}';

        return Card(
          child: ListTile(
            leading: Icon(
              duyuru.okunduMu
                  ? Icons.mark_email_read_outlined
                  : Icons.mark_email_unread_outlined,
            ),
            title: Text(
              duyuru.baslik,
              style: TextStyle(
                fontWeight:
                    duyuru.okunduMu ? FontWeight.normal : FontWeight.bold,
              ),
            ),
            subtitle: Text('${duyuru.gonderen} • $tarih\n${duyuru.icerik}'),
            isThreeLine: true,
            onTap: () => okunduIsaretle(duyuru.id),
          ),
        );
      },
    );
  }
}
