import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SQLITE {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'reportes.db');

    // IMPORTANTE: ÚSALO SOLO 1 VEZ PARA RECREAR LA BASE
    //await deleteDatabase(path);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reportes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tipo TEXT,
            otrotipo TEXT,
            descripcion TEXT,
            fecha TEXT,
            lat REAL,
            lng REAL,
            fotos TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertarReporte({
    required String tipo,
    required String descripcion,
    required String fecha,
    required String otrotipo,
    required double lat,
    required double lng,
    required List<String> fotos,
  }) async {
    final db = await database;

    await db.insert('reportes', {
      'tipo': tipo,
      'descripcion': descripcion,
      'otrotipo': otrotipo,
      'fecha': fecha,
      'lat': lat,
      'lng': lng,
      'fotos': fotos.join(','),
    });
  }

  Future<void> insertarReport(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('reportes', data);
  }

  Future<List<Map<String, dynamic>>> obtenerReportes() async {
    final db = await database;
    return await db.query('reportes', orderBy: 'id DESC');
  }
}
