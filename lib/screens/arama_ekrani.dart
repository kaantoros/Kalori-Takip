import 'package:flutter/material.dart';
import '../models/yiyecek.dart';
import '../services/api_servisi.dart';
import 'ekleme_ekrani.dart';


class AramaEkrani extends StatefulWidget {
  const AramaEkrani({super.key});

  @override
  State<AramaEkrani> createState() => _AramaEkraniState();
}

class _AramaEkraniState extends State<AramaEkrani> {
  final _apiServisi = ApiServisi();
  final _aramaKontrol = TextEditingController();

  List<ArananUrun> _sonuclar = [];
  bool _yukleniyor = false;   
  String? _hataMesaji;        
  bool _aramaYapildi = false; 

  Future<void> _ara() async {
    final kelime = _aramaKontrol.text.trim();
    if (kelime.isEmpty) return; 

    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final sonuclar = await _apiServisi.urunAra(kelime);
      setState(() {
        _sonuclar = sonuclar;
        _aramaYapildi = true;
      });
    } catch (e) {
      setState(() => _hataMesaji =
          'Arama sırasında bir sorun oluştu.\nİnternet bağlantınızı kontrol edin.');
    } finally {
      setState(() => _yukleniyor = false);
    }
  }

  @override
  void dispose() {
    _aramaKontrol.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yiyecek Ara')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _aramaKontrol,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _ara(), // Klavyeden "ara" ile tetiklenir
              decoration: InputDecoration(
                hintText: 'Ürün adı yazın (ör. yoğurt, elma)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _ara,
                ),
              ),
            ),
          ),
          // ---- Sonuç alanı ----
          Expanded(child: _icerikOlustur()),
        ],
      ),
    );
  }

  Widget _icerikOlustur() {
    if (_yukleniyor) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hataMesaji != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_hataMesaji!, textAlign: TextAlign.center),
        ),
      );
    }
    if (!_aramaYapildi) {
      return const Center(
        child: Text('Eklemek istediğiniz ürünü arayın'),
      );
    }
    if (_sonuclar.isEmpty) {
      return const Center(
        child: Text('Sonuç bulunamadı.\nFarklı bir kelime deneyin.',
            textAlign: TextAlign.center),
      );
    }
    return ListView.builder(
      itemCount: _sonuclar.length,
      itemBuilder: (context, indeks) {
        final urun = _sonuclar[indeks];
        return ListTile(
          leading: const Icon(Icons.fastfood_outlined),
          title: Text(urun.ad),
          subtitle: urun.marka.isNotEmpty ? Text(urun.marka) : null,
          trailing: Text(
            '${urun.kalori100g.toStringAsFixed(0)} kcal / 100g',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          onTap: () async {
            final eklendi = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => EklemeEkrani(urun: urun)),
            );
            if (eklendi == true && mounted) {
              Navigator.pop(context);
            }
          },
        );
      },
    );
  }
}
