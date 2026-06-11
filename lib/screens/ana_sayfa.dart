import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/yiyecek.dart';
import '../services/veritabani_servisi.dart';
import 'arama_ekrani.dart';
import 'gecmis_ekrani.dart';


class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  final _veritabani = VeritabaniServisi();
  List<Yiyecek> _bugunkuYiyecekler = [];
  int _gunlukHedef = 2000; 

  
  String get _bugun => DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _verileriYukle();
  }

  
  Future<void> _verileriYukle() async {
    final ayarlar = await SharedPreferences.getInstance();
    final kayitlar = await _veritabani.gunlukKayitlariGetir(_bugun);
    setState(() {
      _gunlukHedef = ayarlar.getInt('gunlukHedef') ?? 2000;
      _bugunkuYiyecekler = kayitlar;
    });
  }


  double get _toplamKalori =>
      _bugunkuYiyecekler.fold(0, (toplam, y) => toplam + y.toplamKalori);


  Future<void> _kaydiSil(Yiyecek yiyecek) async {
    await _veritabani.yiyecekSil(yiyecek.id!);
    _verileriYukle();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${yiyecek.ad} silindi')),
      );
    }
  }

  Future<void> _hedefDuzenle() async {
    final kontrol = TextEditingController(text: _gunlukHedef.toString());
    final yeniHedef = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Günlük Kalori Hedefi'),
        content: TextField(
          controller: kontrol,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'kcal'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(kontrol.text)),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    if (yeniHedef != null && yeniHedef > 0) {
      final ayarlar = await SharedPreferences.getInstance();
      await ayarlar.setInt('gunlukHedef', yeniHedef);
      setState(() => _gunlukHedef = yeniHedef);
    }
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;
    final oran = (_toplamKalori / _gunlukHedef).clamp(0.0, 1.0);
    final hedefAsildi = _toplamKalori > _gunlukHedef;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalori Takip'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Geçmiş',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GecmisEkrani()),
              );
              _verileriYukle();
            },
          ),
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Hedef belirle',
            onPressed: _hedefDuzenle,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _verileriYukle,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: renkler.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      DateFormat('d MMMM yyyy', 'tr_TR').format(DateTime.now()),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_toplamKalori.toStringAsFixed(0)} / $_gunlukHedef kcal',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: hedefAsildi ? renkler.error : renkler.onPrimaryContainer,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: oran,
                        minHeight: 10,
                        color: hedefAsildi ? renkler.error : renkler.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hedefAsildi
                          ? 'Günlük hedefi ${(_toplamKalori - _gunlukHedef).toStringAsFixed(0)} kcal aştın'
                          : 'Hedefe ${(_gunlukHedef - _toplamKalori).toStringAsFixed(0)} kcal kaldı',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Bugün Yedikleriniz',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            // 
            if (_bugunkuYiyecekler.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text('Henüz kayıt yok.\nSağ alttaki + butonuyla yiyecek ekleyin.',
                      textAlign: TextAlign.center),
                ),
              )
            else
              ..._bugunkuYiyecekler.map(
                (y) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: renkler.secondaryContainer,
                      child: const Icon(Icons.restaurant),
                    ),
                    title: Text(y.ad),
                    subtitle: Text('${y.gramaj.toStringAsFixed(0)} g'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${y.toplamKalori.toStringAsFixed(0)} kcal',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _kaydiSil(y),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AramaEkrani()),
          );
          _verileriYukle(); // Geri dönüldüğünde listeyi güncelle
        },
        icon: const Icon(Icons.add),
        label: const Text('Yiyecek Ekle'),
      ),
    );
  }
}
