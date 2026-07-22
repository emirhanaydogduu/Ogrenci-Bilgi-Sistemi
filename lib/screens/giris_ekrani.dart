import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/giris_cevabi.dart';
import '../services/auth_service.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniDurumu();
}

class _GirisEkraniDurumu extends State<GirisEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _numaraKontrolcusu = TextEditingController(text: '20231024050');
  final _sifreKontrolcusu = TextEditingController(text: '123456');
  final _authService = AuthService();

  bool _sifreGizliMi = true;
  bool _girisYapiliyorMu = false;
  String _hataMesaji = '';

  @override
  void dispose() {
    _numaraKontrolcusu.dispose();
    _sifreKontrolcusu.dispose();
    super.dispose();
  }

  Future<void> _girisYap() async {
    FocusScope.of(context).unfocus();

    if (!(_formAnahtari.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _girisYapiliyorMu = true;
      _hataMesaji = '';
    });

    final GirisCevabi cevap = await _authService.girisYap(
      ogrenciNo: _numaraKontrolcusu.text,
      sifre: _sifreKontrolcusu.text,
    );

    if (!mounted) return;

    if (!cevap.basarili) {
      setState(() {
        _girisYapiliyorMu = false;
        _hataMesaji = cevap.mesaj;
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('oturumAcik', true);

    if (cevap.ogrenciId != null) {
      await prefs.setInt('ogrenciId', cevap.ogrenciId!);
    }
    if (cevap.ogrenciNo != null) {
      await prefs.setString('ogrenciNo', cevap.ogrenciNo!);
    }
    if (cevap.adSoyad != null) {
      await prefs.setString('ogrenciAdSoyad', cevap.adSoyad!);
    }

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/ana',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final karanlikModMu = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formAnahtari,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.school,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'KAMPÜS OBS',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Öğrenci Bilgi Sistemi',
                  style: TextStyle(
                    color: karanlikModMu ? Colors.grey[400] : Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 32),
                if (_hataMesaji.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.redAccent),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _hataMesaji,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                TextFormField(
                  controller: _numaraKontrolcusu,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  enabled: !_girisYapiliyorMu,
                  decoration: InputDecoration(
                    labelText: 'Öğrenci Numarası',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                  validator: (deger) {
                    if (deger == null || deger.trim().isEmpty) {
                      return 'Numaranızı girin';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _sifreKontrolcusu,
                  obscureText: _sifreGizliMi,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  enabled: !_girisYapiliyorMu,
                  onFieldSubmitted: (_) {
                    if (!_girisYapiliyorMu) {
                      _girisYap();
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _sifreGizliMi ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: _girisYapiliyorMu
                          ? null
                          : () {
                              setState(() {
                                _sifreGizliMi = !_sifreGizliMi;
                              });
                            },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                  ),
                  validator: (deger) {
                    if (deger == null || deger.isEmpty) {
                      return 'Şifrenizi girin';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _girisYapiliyorMu ? null : _girisYap,
                    child: _girisYapiliyorMu
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'GİRİŞ YAP',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
