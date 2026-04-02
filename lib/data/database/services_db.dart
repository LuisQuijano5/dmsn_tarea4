import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' ;

class ServicesDB{
  static final nameDB = "SERVICESDB";
  static final versionDB = 1; 

  static Database? _database; 


  Future<Database?> get database async{
    return _database ?? (_database = await _initDatabase());
  }
  
  Future<Database?> _initDatabase() async {
    Directory folder = await getApplicationDocumentsDirectory();
    String pathDB = join(folder.path, nameDB);
    return openDatabase(
      pathDB,
      version: versionDB,
      onCreate: createTables
    );
  }

  Future <int> INSERT(Map<String, dynamic> data, tblName) async{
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
        FOREIGN KEY (id_category) REFERENCES Categories (id)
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
        FOREIGN KEY (id_client) REFERENCES Clients (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE Order_Details (
        id_client INTEGER,
        no_order INTEGER,
        id_service INTEGER,
        quantity INTEGER,
        PRIMARY KEY (id_client, no_order, id_service),
        FOREIGN KEY (id_client) REFERENCES Clients (id),
        FOREIGN KEY (no_order) REFERENCES Orders (no),
        FOREIGN KEY (id_service) REFERENCES Services (id)
      )
    ''');
  }
}