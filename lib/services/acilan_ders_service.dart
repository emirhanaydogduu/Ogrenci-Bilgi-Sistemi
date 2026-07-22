import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/secilebilir_ders.dart';

class AcilanDersService {
  static const String baseUrl = 'http://10.0.2.2:8080';

  Future<List<SecilebilirDers>> acilanDersleriGetir(String donem) async {
    final uri = Uri.parse(
      '$baseUrl/api/acilan-dersler',
    ).replace(queryParameters: {'donem': donem});

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Acilan dersler alinamadi (${response.statusCode})');
    }

    final List<dynamic> jsonListe = jsonDecode(utf8.decode(response.bodyBytes));

    return jsonListe
        .map((json) => SecilebilirDers.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
