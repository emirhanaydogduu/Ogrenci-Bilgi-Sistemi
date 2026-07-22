import 'package:flutter/material.dart';
import '../models/danisman.dart';

class DanismanBilgileriSayfasi extends StatelessWidget {
  final Danisman danisman;
  const DanismanBilgileriSayfasi({super.key, required this.danisman});
  String _deger(String value) => value.trim().isEmpty ? '-' : value;
  @override
  Widget build(BuildContext context) {
    final fotografVar = danisman.fotografUrl?.trim().isNotEmpty ?? false;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.2),
                backgroundImage: fotografVar
                    ? NetworkImage(danisman.fotografUrl!)
                    : null,
                child: fotografVar
                    ? null
                    : Icon(
                        Icons.person_pin_rounded,
                        size: 60,
                        color: Theme.of(context).colorScheme.primary,
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                _deger(danisman.adSoyad),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Akademik Danışman',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 24),
              const Divider(),
              _satir(context, Icons.email, 'E-Posta', danisman.email),
              _satir(context, Icons.phone, 'Telefon', danisman.telefon),
              _satir(context, Icons.room, 'Ofis', danisman.ofis),
              _satir(
                context,
                Icons.access_time,
                'Görüşme Saatleri',
                danisman.gorusmeSaatleri,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _satir(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(title),
    subtitle: Text(_deger(value)),
  );
}
