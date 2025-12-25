import '../../core/product_csv_loader.dart';
import '../../models/product.dart';
import '../local/app_database.dart';
import '../local/product_dao.dart';

class ProductRepository {
  ProductDao? _dao;

  Future<ProductDao> get _productDao async {
    _dao ??= ProductDao(await AppDatabase.instance.db);
    return _dao!;
  }

  Future<int> dbCount() async {
    final dao = await _productDao;
    return dao.count();
  }

  Future<List<Product>> getProducts() async {
    final dao = await _productDao;
    return dao.getAll();
  }

  Future<void> seedIfEmpty() async {
    final dao = await _productDao;

    final c = await dao.count();
    // ignore: avoid_print
    print('REPO seedIfEmpty -> current db count=$c');

    if (c > 0) return;

    final items = await ProductCsvLoader.load(); // auto delimiter sürümünü kullanıyorsan bu yeter
    // ignore: avoid_print
    print('REPO seedIfEmpty -> csv items=${items.length}');

    if (items.isEmpty) return;

    await dao.insertAll(items);

    final after = await dao.count();
    // ignore: avoid_print
    print('REPO seedIfEmpty -> after insert db count=$after');
  }

  Future<void> resetFromCsv() async {
    final dao = await _productDao;

    final items = await ProductCsvLoader.load();
    // ignore: avoid_print
    print('REPO resetFromCsv -> csv items=${items.length}');

    await dao.clear();
    if (items.isNotEmpty) {
      await dao.insertAll(items);
    }

    final after = await dao.count();
    // ignore: avoid_print
    print('REPO resetFromCsv -> after reset db count=$after');
  }

  Future<void> toggleFavorite(Product p) async {
    final dao = await _productDao;
    if (p.id == null) return; // DB’den gelmemişse
    await dao.setFavorite(p.id!, !p.isFavorite);
  }
}
