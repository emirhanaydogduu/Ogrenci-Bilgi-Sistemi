import 'package:shared_preferences/shared_preferences.dart';

class OturumService {
  static const String _oturumAcikAnahtari = 'oturumAcik';
  static const String _ogrenciIdAnahtari = 'ogrenciId';
  static const String _ogrenciNoAnahtari = 'ogrenciNo';
  static const String _ogrenciAdSoyadAnahtari = 'ogrenciAdSoyad';

  Future<bool> oturumAcikMi() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_oturumAcikAnahtari) ?? false;
  }

  Future<void> oturumuKaydet({
    int? ogrenciId,
    String? ogrenciNo,
    String? adSoyad,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_oturumAcikAnahtari, true);

    if (ogrenciId != null) {
      await prefs.setInt(_ogrenciIdAnahtari, ogrenciId);
    }
    if (ogrenciNo != null) {
      await prefs.setString(_ogrenciNoAnahtari, ogrenciNo);
    }
    if (adSoyad != null) {
      await prefs.setString(_ogrenciAdSoyadAnahtari, adSoyad);
    }
  }


  Future<String?> ogrenciNoGetir() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_ogrenciNoAnahtari);
  }

  Future<int?> ogrenciIdGetir() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_ogrenciIdAnahtari);
  }

  Future<void> oturumuKapat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_oturumAcikAnahtari);
    await prefs.remove(_ogrenciIdAnahtari);
    await prefs.remove(_ogrenciNoAnahtari);
    await prefs.remove(_ogrenciAdSoyadAnahtari);
  }
}
