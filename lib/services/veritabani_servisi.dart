import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/yiyecek.dart';


class VeritabaniServisi {
  static final VeritabaniServisi _instance = VeritabaniServisi._internal();
  factory VeritabaniServisi() => _instance;
  VeritabaniServisi._internal();

  static Database? _db;

  Future<Database> get db async {
    _db ??= await _veritabaniniBaslat();
    return _db!;
  }


  Future<Database> _veritabaniniBaslat() async {
    final yol = join(await getDatabasesPath(), 'kalori_takip.db');
    return openDatabase(
      yol,
      version: 1,
      onCreate: (db, surum) async {

        await db.execute('''
          CREATE TABLE yiyecekler (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ad TEXT NOT NULL,
            kalori100g REAL NOT NULL,
            gramaj REAL NOT NULL,
            tarih TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> yiyecekEkle(Yiyecek yiyecek) async {
    final database = await db;
    return database.insert('yiyecekler', yiyecek.toMap());
  }

  Future<List<Yiyecek>> gunlukKayitlariGetir(String tarih) async {
    final database = await db;
    final sonuc = await database.query(
      'yiyecekler',
      where: 'tarih = ?',
      whereArgs: [tarih],
      orderBy: 'id DESC',
    );
    return sonuc.map((satir) => Yiyecek.fromMap(satir)).toList();
  }

  Future<int> yiyecekSil(int id) async {
    final database = await db;
    return database.delete('yiyecekler', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> gunlukToplamlariGetir() async {
    final database = await db;
    return database.rawQuery('''
      SELECT tarih, SUM(kalori100g * gramaj / 100) AS toplam, COUNT(*) AS adet
      FROM yiyecekler
      GROUP BY tarih
      ORDER BY tarih DESC
    ''');
  }
}
