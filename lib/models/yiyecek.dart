
class Yiyecek {
  final int? id;       
  final String ad;    
  final double kalori100g; 
  final double gramaj;  
  final String tarih;     

  Yiyecek({
    this.id,
    required this.ad,
    required this.kalori100g,
    required this.gramaj,
    required this.tarih,
  });

 
  double get toplamKalori => (kalori100g * gramaj) / 100;


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'kalori100g': kalori100g,
      'gramaj': gramaj,
      'tarih': tarih,
    };
  }

  factory Yiyecek.fromMap(Map<String, dynamic> map) {
    return Yiyecek(
      id: map['id'] as int?,
      ad: map['ad'] as String,
      kalori100g: (map['kalori100g'] as num).toDouble(),
      gramaj: (map['gramaj'] as num).toDouble(),
      tarih: map['tarih'] as String,
    );
  }
}


class ArananUrun {
  final String ad;       
  final String marka;     
  final double kalori100g; 

  ArananUrun({
    required this.ad,
    required this.marka,
    required this.kalori100g,
  });
}
