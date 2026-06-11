import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/yiyecek.dart';
import '../services/veritabani_servisi.dart';


class EklemeEkrani extends StatefulWidget {
  final ArananUrun urun; // Arama ekranından gelen seçili ürün

  const EklemeEkrani({super.key, required this.urun});

  @override
  State<EklemeEkrani> createState() => _EklemeEkraniState();
}

class _EklemeEkraniState extends State<EklemeEkrani> {
  final _veritabani = VeritabaniServisi();
  final _gramajKontrol = TextEditingController(text: '100');
  double _gramaj = 100; // Varsayılan porsiyon: 100 gram

  double get _toplamKalori => (widget.urun.kalori100g * _gramaj) / 100;

  Future<void> _kaydet() async {
    if (_gramaj <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen geçerli bir gramaj girin')),
      );
      return;
    }

    final yeniKayit = Yiyecek(
      ad: widget.urun.ad,
      kalori100g: widget.urun.kalori100g,
      gramaj: _gramaj,
      tarih: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    await _veritabani.yiyecekEkle(yeniKayit);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.urun.ad} eklendi')),
      );
      Navigator.pop(context, true); 
    }
  }

  @override
  void dispose() {
    _gramajKontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Porsiyon Belirle')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.fastfood, size: 36),
                title: Text(widget.urun.ad,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    '${widget.urun.kalori100g.toStringAsFixed(0)} kcal / 100 g'
                    '${widget.urun.marka.isNotEmpty ? '\n${widget.urun.marka}' : ''}'),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _gramajKontrol,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Miktar',
                suffixText: 'gram',
                prefixIcon: Icon(Icons.scale),
              ),
              onChanged: (deger) {
                setState(() => _gramaj = double.tryParse(deger) ?? 0);
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [50, 100, 150, 200, 250].map((g) {
                return ChoiceChip(
                  label: Text('$g g'),
                  selected: _gramaj == g.toDouble(),
                  onSelected: (_) {
                    setState(() {
                      _gramaj = g.toDouble();
                      _gramajKontrol.text = g.toString();
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: renkler.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('Toplam Kalori'),
                  Text(
                    '${_toplamKalori.toStringAsFixed(0)} kcal',
                    style: Theme.of(context)
                        .textTheme
                        .headlineLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _kaydet,
              icon: const Icon(Icons.check),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Günlüğe Ekle', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
