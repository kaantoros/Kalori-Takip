import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/veritabani_servisi.dart';

class GecmisEkrani extends StatefulWidget {
  const GecmisEkrani({super.key});

  @override
  State<GecmisEkrani> createState() => _GecmisEkraniState();
}
class _GecmisEkraniState extends State<GecmisEkrani> {
  final _veritabani = VeritabaniServisi();
  List<Map<String, dynamic>> _gunlukToplamlar = [];
  int _gunlukHedef = 2000;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  Future<void> _verileriYukle() async {
    final ayarlar = await SharedPreferences.getInstance();
    final toplamlar = await _veritabani.gunlukToplamlariGetir();
    setState(() {
      _gunlukHedef = ayarlar.getInt('gunlukHedef') ?? 2000;
      _gunlukToplamlar = toplamlar;
    });
  }

  String _tarihiBicimlendir(String tarih) {
    final t = DateTime.parse(tarih);
    final bugun = DateTime.now();
    if (DateFormat('yyyy-MM-dd').format(bugun) == tarih) return 'Bugün';
    if (DateFormat('yyyy-MM-dd')
            .format(bugun.subtract(const Duration(days: 1))) ==
        tarih) {
      return 'Dün';
    }
    return DateFormat('d MMMM yyyy', 'tr_TR').format(t);
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Geçmiş')),
      body: _gunlukToplamlar.isEmpty
          ? const Center(child: Text('Henüz kayıt bulunmuyor'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _gunlukToplamlar.length,
              itemBuilder: (context, indeks) {
                final gun = _gunlukToplamlar[indeks];
                final toplam = (gun['toplam'] as num).toDouble();
                final adet = gun['adet'] as int;
                final hedefAsildi = toplam > _gunlukHedef;

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: hedefAsildi
                          ? renkler.errorContainer
                          : renkler.primaryContainer,
                      child: Icon(
                        hedefAsildi
                            ? Icons.trending_up
                            : Icons.check_circle_outline,
                        color: hedefAsildi ? renkler.error : renkler.primary,
                      ),
                    ),
                    title: Text(_tarihiBicimlendir(gun['tarih'] as String)),
                    subtitle: Text('$adet kayıt'),
                    trailing: Text(
                      '${toplam.toStringAsFixed(0)} kcal',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: hedefAsildi ? renkler.error : null,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
