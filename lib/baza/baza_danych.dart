import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../modele/wizyta.dart';
import '../modele/woda_wpis.dart';

class BazaDanych {
  static final BazaDanych instance = BazaDanych._init();
  static Database? _database;

  BazaDanych._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wizyty.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    //Tabela dla nawodnienia
    await db.execute('''
      CREATE TABLE woda_wpisy(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        data TEXT NOT NULL,
        godzina TEXT NOT NULL,
        ilosc INTEGER NOT NULL
      )
    ''');
  }

  //FUNKCJE DLA WODY
  Future<int> dodajWpisWody(WodaWpis wpis) async {
    final db = await instance.database;
    return await db.insert('woda_wpisy', wpis.toMap());
  }

  Future<int> usunWpisWody(int id) async {
    final db = await instance.database;
    return await db.delete('woda_wpisy', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<WodaWpis>> pobierzWpisyWodyZDnia(String data) async {
    final db = await instance.database;
    final result = await db.query(
      'woda_wpisy',
      where: 'data = ?',
      whereArgs: [data],
      orderBy: 'id DESC',
    );
    return result.map((e) => WodaWpis.fromMap(e)).toList();
  }

  Future<List<Map<String, dynamic>>> pobierzHistorieWody() async {
    final db = await instance.database;
    return await db.rawQuery(
      'SELECT data, SUM(ilosc) as suma FROM woda_wpisy GROUP BY data ORDER BY data DESC',
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
