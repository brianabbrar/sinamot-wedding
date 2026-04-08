import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // --- PEMBUATAN TABEL ---
  Future<void> _createDb(Database db) async {
    // Tabel Venues (Sudah ditambahkan kolom facilities)
    await db.execute('''
      CREATE TABLE venues (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        location TEXT,
        capacity TEXT,
        facilities TEXT, 
        rating TEXT,
        imageUrl TEXT
      )
    ''');

    // Tabel Orders
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderID TEXT,
        eventName TEXT,
        eventDate TEXT,
        eventTime TEXT,
        venueId INTEGER,
        description TEXT,
        brideName TEXT,
        groomName TEXT,
        budget REAL,
        status TEXT
      )
    ''');
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'sinamot_v4.db'); // Nama file DB baru (v4)
    return await openDatabase(
      path,
      version: 1, // Kita set 1 karena nama file DB baru, jadi otomatis onCreate
      onCreate: (db, version) async {
        await _createDb(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < newVersion) {
          // Jika ingin menambah kolom ke DB yang sudah ada tanpa hapus data:
          // await db.execute("ALTER TABLE venues ADD COLUMN facilities TEXT");
          
          // Cara cepat (tapi data lama hilang):
          await db.execute("DROP TABLE IF EXISTS orders");
          await db.execute("DROP TABLE IF EXISTS venues");
          await _createDb(db);
        }
      },
    );
  }

  // --- OPERASI DATABASE ORDERS ---
  
  Future<int> insertOrder(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('orders', row);
  }

  Future<List<Map<String, dynamic>>> queryOrders() async {
    Database db = await database;
    return await db.query('orders', orderBy: "id DESC");
  }

  Future<int> updateOrder(int id, Map<String, dynamic> row) async {
    Database db = await database;
    return await db.update('orders', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteOrder(int id) async {
    Database db = await database;
    return await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  // --- OPERASI DATABASE VENUES ---

  Future<int> insertVenue(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('venues', row);
  }

  Future<List<Map<String, dynamic>>> queryVenues() async {
    Database db = await database;
    return await db.query('venues', orderBy: "id DESC");
  }

  // Ambil 1 venue berdasarkan ID (Berguna untuk halaman Detail Order)
  Future<Map<String, dynamic>?> getVenueById(int id) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query('venues', where: 'id = ?', whereArgs: [id]);
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateVenue(int id, Map<String, dynamic> row) async {
    Database db = await database;
    return await db.update('venues', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteVenue(int id) async {
    Database db = await database;
    return await db.delete('venues', where: 'id = ?', whereArgs: [id]);
  }
}