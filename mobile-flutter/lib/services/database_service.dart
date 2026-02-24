import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('reportes_insitu.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNull = 'TEXT';
    const intType = 'INTEGER NOT NULL';
    const intTypeNull = 'INTEGER';

    // Tabla de reportes
    await db.execute('''
      CREATE TABLE reports (
        id $idType,
        server_id $intTypeNull,
        client_id $textType,
        user_id $intType,
        title $textType,
        description $textTypeNull,
        latitude $textTypeNull,
        longitude $textTypeNull,
        location_name $textTypeNull,
        status $textType,
        created_at $textType,
        updated_at $textType,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Tabla de imágenes
    await db.execute('''
      CREATE TABLE report_images (
        id $idType,
        server_id $intTypeNull,
        report_id $intType,
        filename $textType,
        file_path $textType,
        file_size $intTypeNull,
        description $textTypeNull,
        created_at $textType,
        synced INTEGER DEFAULT 0,
        FOREIGN KEY (report_id) REFERENCES reports (id) ON DELETE CASCADE
      )
    ''');

    // Tabla de audios
    await db.execute('''
      CREATE TABLE report_audios (
        id $idType,
        server_id $intTypeNull,
        report_id $intType,
        filename $textType,
        file_path $textType,
        file_size $intTypeNull,
        duration $intTypeNull,
        created_at $textType,
        synced INTEGER DEFAULT 0,
        FOREIGN KEY (report_id) REFERENCES reports (id) ON DELETE CASCADE
      )
    ''');

    // Tabla de configuración/usuario
    await db.execute('''
      CREATE TABLE user_config (
        key $textType,
        value $textType
      )
    ''');
  }

  // CRUD para Reportes
  Future<int> createReport(Map<String, dynamic> report) async {
    final db = await database;
    return await db.insert('reports', report);
  }

  Future<List<Map<String, dynamic>>> getAllReports() async {
    final db = await database;
    return await db.query('reports', orderBy: 'created_at DESC');
  }

  Future<Map<String, dynamic>?> getReport(int id) async {
    final db = await database;
    final results = await db.query(
      'reports',
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateReport(int id, Map<String, dynamic> report) async {
    final db = await database;
    return await db.update(
      'reports',
      report,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteReport(int id) async {
    final db = await database;
    return await db.delete(
      'reports',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD para Imágenes
  Future<int> createImage(Map<String, dynamic> image) async {
    final db = await database;
    return await db.insert('report_images', image);
  }

  Future<List<Map<String, dynamic>>> getReportImages(int reportId) async {
    final db = await database;
    return await db.query(
      'report_images',
      where: 'report_id = ?',
      whereArgs: [reportId],
    );
  }

  // CRUD para Audios
  Future<int> createAudio(Map<String, dynamic> audio) async {
    final db = await database;
    return await db.insert('report_audios', audio);
  }

  Future<List<Map<String, dynamic>>> getReportAudios(int reportId) async {
    final db = await database;
    return await db.query(
      'report_audios',
      where: 'report_id = ?',
      whereArgs: [reportId],
    );
  }

  // Obtener reportes no sincronizados
  Future<List<Map<String, dynamic>>> getUnsyncedReports() async {
    final db = await database;
    return await db.query(
      'reports',
      where: 'synced = ?',
      whereArgs: [0],
    );
  }

  // Marcar reporte como sincronizado
  Future<int> markReportAsSynced(int id, int serverId) async {
    final db = await database;
    return await db.update(
      'reports',
      {'synced': 1, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
