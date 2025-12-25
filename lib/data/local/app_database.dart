import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'ekomix.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (d, v) async {
        await d.execute('''
CREATE TABLE products(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  brand TEXT NOT NULL,
  category TEXT NOT NULL,
  ingredients TEXT NOT NULL,
  priceA101 REAL NOT NULL DEFAULT 0,
  priceBim REAL NOT NULL DEFAULT 0,
  priceMigros REAL NOT NULL DEFAULT 0,
  isFavorite INTEGER NOT NULL DEFAULT 0
)
''');
      },
    );
    return _db!;
  }
}
