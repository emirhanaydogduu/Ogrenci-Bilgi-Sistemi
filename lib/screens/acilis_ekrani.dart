import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AcilisEkrani extends StatefulWidget {
  const AcilisEkrani({super.key});

  @override
  State<AcilisEkrani> createState() => _AcilisEkraniDurumu();
}

class _AcilisEkraniDurumu extends State<AcilisEkrani> {
  @override
  void initState() {
    super.initState();
    _oturumKontroluYap();
  }

  Future<void> _oturumKontroluYap() async {
    final prefs = await SharedPreferences.getInstance();
    final girisYapildiMi = prefs.getBool('oturumAcik') ?? false;

    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      girisYapildiMi ? '/ana' : '/giris',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school, size: 80, color: Color(0xFF38BDF8)),
            SizedBox(height: 20),
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text(
              'Sistem Başlatılıyor...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
