import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/donem.dart';

class NotlarSonucu {
  final List<Donem> donemler;
  final double genelNotOrtalamasi;
  final int toplamKredi;

  const NotlarSonucu({
    required this.donemler,
    required this.genelNotOrtalamasi,
    required this.toplamKredi,
  });
}

class NotService {
  static const String _baseUrl = 'http://10.0.2.2:8080';

  Future<NotlarSonucu> notlariGetir(String ogrenciNo) async {
    final uri = Uri.parse('$_baseUrl/api/ogrenciler/$ogrenciNo/notlar');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Not bilgileri alınamadı (${response.statusCode}).');
    }

    final veri = jsonDecode(utf8.decode(response.bodyBytes));
    if (veri is! Map<String, dynamic>) {
      throw Exception('Not servisi geçersiz veri döndürdü.');
    }

    final donemVerileri = veri['donemler'] as List<dynamic>? ?? const [];
    return NotlarSonucu(
      donemler: donemVerileri
          .map((d) => Donem.fromJson(d as Map<String, dynamic>))
          .toList(),
      genelNotOrtalamasi:
          (veri['genelNotOrtalamasi'] as num?)?.toDouble() ?? 0,
      toplamKredi: (veri['toplamKredi'] as num?)?.toInt() ?? 0,
    );
  }
}
