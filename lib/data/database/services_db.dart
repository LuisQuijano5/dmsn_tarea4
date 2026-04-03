import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class ServicesDB {
  static final nameDB = "SERVICESDB";
  static final versionDB = 4; 

  static Database? _database; 

  Future<Database?> get database async {
    return _database ?? (_database = await _initDatabase());
  }
  
  Future<Database?> _initDatabase() async {
    Directory folder = await getApplicationDocumentsDirectory();
    String pathDB = join(folder.path, nameDB);
    return openDatabase(
      pathDB,
      version: versionDB,
      onConfigure: (db) async {
        // This enforces foreign key constraints!
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: createTables
    );
  }

  Future<int> INSERT(Map<String, dynamic> data, tblName) async {
    var conection = await database; 
    return conection!.insert(tblName, data);
  }

  Future<int> UPDATE({required Map<String, dynamic> data, required int id, required String tblName, String column = 'id'}) async {
    var connection = await database; 
    return await connection!.update(
      tblName, 
      data,
      where: '$column = ?', 
      whereArgs: [id]
    );
  }

  Future<int> DELETE({required int id, required String tblName, String column = 'id'}) async {
    var connection = await database; 
    return await connection!.delete(
      tblName, 
      where: '$column = ?', 
      whereArgs: [id]
    );
  }

  Future<List<T>> SELECT<T>({
    required String tblName, 
    required T Function(Map<String, dynamic>) factory,
    int? id,
    String column = 'id',
  }) async {
    final db = await database;
    List<Map<String, dynamic>> res;

    if (id != null) {
      res = await db!.query(
        tblName,
        where: '$column = ?',
        whereArgs: [id],
      );
    } else {
      res = await db!.query(tblName);
    }

    return res.map((entry) => factory(entry)).toList();
  }


  //Aqui todo aunque no sea lo mejor
  Future<int> getTotalClients() async {
    final db = await database;
    final res = await db!.rawQuery('SELECT COUNT(*) as count FROM Clients');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<int> getActiveServices() async {
    final db = await database;
    final res = await db!.rawQuery('SELECT COUNT(*) as count FROM Services WHERE available = 1');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  Future<Map<String, int>> getOrdersByStatus() async {
    final db = await database;
    final res = await db!.rawQuery('SELECT status, COUNT(*) as count FROM Orders GROUP BY status');
    Map<String, int> data = {};
    for (var row in res) {
      if (row['status'] != null) {
        data[row['status'] as String] = row['count'] as int;
      }
    }
    return data;
  }

  Future<Map<int, int>> getOrdersByMonth() async {
    final db = await database;
    final res = await db!.rawQuery("SELECT strftime('%m', order_date) as month, COUNT(*) as count FROM Orders WHERE order_date IS NOT NULL GROUP BY month");
    Map<int, int> data = {};
    for (var row in res) {
      if (row['month'] != null) {
        int month = int.parse(row['month'] as String);
        data[month] = row['count'] as int;
      }
    }
    return data;
  }

  Future<void> createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        lastName TEXT,
        birth TEXT,
        email TEXT,
        phone TEXT,
        address TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE Categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE Services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        un_price REAL,
        description TEXT,
        available INTEGER,
        id_category INTEGER,
        FOREIGN KEY (id_category) REFERENCES Categories (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE Orders (
        no INTEGER PRIMARY KEY AUTOINCREMENT,
        id_client INTEGER,
        status TEXT,
        order_date TEXT,
        delivery_date TEXT,
        notify INTEGER,
        employee_email TEXT,
        total REAL,
        FOREIGN KEY (id_client) REFERENCES Clients (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE Order_Details (
        id_client INTEGER,
        no_order INTEGER,
        id_service INTEGER,
        quantity INTEGER,
        PRIMARY KEY (id_client, no_order, id_service),
        FOREIGN KEY (id_client) REFERENCES Clients (id) ON DELETE CASCADE,
        FOREIGN KEY (no_order) REFERENCES Orders (no) ON DELETE CASCADE,
        FOREIGN KEY (id_service) REFERENCES Services (id) ON DELETE CASCADE
      )
    '''); 
  }
}