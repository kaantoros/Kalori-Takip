import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/yiyecek.dart';


class ApiServisi {

  static const String _temelAdres = 'https://tr.openfoodfacts.org/cgi/search.pl';


  Future<List<ArananUrun>> urunAra(String kelime) async {

    final uri = Uri.parse(_temelAdres).replace(queryParameters: {
      'search_terms': kelime,
      'search_simple': '1',
      'action': 'process',
      'json': '1',
      'page_size': '25',
      'fields': 'product_name,brands,nutriments',
    });

    final cevap = await http.get(
      uri,
      headers: {'User-Agent': 'KaloriTakip - Flutter Ogrenci Projesi'},
    );

    if (cevap.statusCode != 200) {
      throw Exception('API hatası: ${cevap.statusCode}');
    }

    final veri = json.decode(cevap.body) as Map<String, dynamic>;
    final urunler = (veri['products'] as List<dynamic>? ?? []);

    final sonuclar = <ArananUrun>[];
    for (final urun in urunler) {
      final ad = (urun['product_name'] ?? '').toString().trim();
      final marka = (urun['brands'] ?? '').toString().trim();
      final besinler = urun['nutriments'] as Map<String, dynamic>? ?? {};
      final kalori = besinler['energy-kcal_100g'];

      if (ad.isEmpty || kalori == null) continue;

      sonuclar.add(ArananUrun(
        ad: ad,
        marka: marka,
        kalori100g: (kalori as num).toDouble(),
      ));
    }
    return sonuclar;
  }
}
