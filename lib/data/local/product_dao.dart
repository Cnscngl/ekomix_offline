import 'package:sqflite/sqflite.dart';
import '../../models/product.dart';

class ProductDao {
  final Database db;
  ProductDao(this.db);

  Future<int> count() async {
    final r = await db.rawQuery('SELECT COUNT(*) AS c FROM products');
    return (r.first['c'] as int?) ?? 0;
  }

  Future<List<Product>> getAll() async {
    final rows = await db.query('products', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(_fromRow).toList();
  }

  Future<void> insertAll(List<Product> items) async {
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final p in items) {
        batch.insert(
          'products',
          {
            'name': p.name,
            'brand': p.brand,
            'category': p.category,
            'ingredients': p.ingredients,
            'priceA101': p.priceA101,
            'priceBim': p.priceBim,
            'priceMigros': p.priceMigros,
            'isFavorite': p.isFavorite ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> clear() async {
    await db.delete('products');
  }

  Future<void> setFavorite(int id, bool fav) async {
    await db.update(
      'products',
      {'isFavorite': fav ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Product _fromRow(Map<String, Object?> r) {
    return Product(
      id: (r['id'] as int?),
      name: (r['name'] as String?) ?? '',
      brand: (r['brand'] as String?) ?? '',
      category: (r['category'] as String?) ?? '',
      ingredients: (r['ingredients'] as String?) ?? '',
      priceA101: (r['priceA101'] as num?)?.toDouble() ?? 0,
      priceBim: (r['priceBim'] as num?)?.toDouble() ?? 0,
      priceMigros: (r['priceMigros'] as num?)?.toDouble() ?? 0,
      isFavorite: ((r['isFavorite'] as int?) ?? 0) == 1,
    );
  }
}
