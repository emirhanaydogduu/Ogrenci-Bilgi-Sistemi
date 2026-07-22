import 'package:flutter/material.dart';

import 'core/tema_yoneticisi.dart';
import 'screens/acilis_ekrani.dart';
import 'screens/ana_ekran.dart';
import 'screens/giris_ekrani.dart';

class ObsUygulamasi extends StatelessWidget {
  const ObsUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaYoneticisi,
      builder: (context, mevcutMod, child) {
        return MaterialApp(
          title: 'Kampüs OBS',
          debugShowCheckedModeBanner: false,
          themeMode: mevcutMod,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: const Color(0xFF0284C7),
            scaffoldBackgroundColor: const Color(0xFFF1F5F9),
            cardColor: Colors.white,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0284C7),
              secondary: Color(0xFF16A34A),
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: const Color(0xFF38BDF8),
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            cardColor: const Color(0xFF1E293B),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF38BDF8),
              secondary: Color(0xFF4ADE80),
            ),
          ),
          routes: {
            '/giris': (context) => const GirisEkrani(),
            '/ana': (context) => const AnaEkran(),
          },
          home: const AcilisEkrani(),
        );
      },
    );
  }
}
