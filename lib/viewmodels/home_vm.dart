import 'package:flutter/foundation.dart';
import '../data/repositories/product_repository.dart';
import '../models/product.dart';

class HomeVM extends ChangeNotifier {
  final ProductRepository repo;
  HomeVM(this.repo);

  bool loading = true;
  String? error;

  List<Product> _all = [];
  List<Product> items = [];

  String query = '';
  String? categoryFilter;
  bool onlyFavorites = false;

  int dbTotal = 0;

  bool _initStarted = false;

  Future<void> init() async {
    // init iki kere tetiklenirse (Provider/Hot restart) çakışmasın
    if (_initStarted) return;
    _initStarted = true;

    loading = true;
    error = null;
    notifyListeners();

    try {
      // DB boşsa seed et
      await repo.seedIfEmpty();

      // seed sonrası sayıyı gör
      await _load();

      // ignore: avoid_print
      print('HOME_VM init done. dbTotal=$dbTotal items=${items.length}');
    } catch (e, st) {
      error = e.toString();
      _all = [];
      items = [];
      dbTotal = 0;

      // ignore: avoid_print
      print('HOME_VM ERROR: $e');
      // ignore: avoid_print
      print(st);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _load() async {
    dbTotal = await repo.dbCount();
    _all = await repo.getProducts();
    _applyFilters();
  }

  void _applyFilters() {
    Iterable<Product> r = _all;

    if (onlyFavorites) {
      r = r.where((p) => p.isFavorite);
    }

    if (categoryFilter != null) {
      r = r.where((p) => p.category == categoryFilter);
    }
    //filtreleme yapar.
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      r = r.where((p) =>
      p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q));
    }

    items = r.toList();
  }

  List<String> get categories {
    final set = <String>{};
    for (final p in _all) {
      final c = p.category.trim();
      if (c.isNotEmpty) set.add(c);
    }
    final list = set.toList()..sort();
    return list;
  }

  void setQuery(String q) {
    query = q;
    _applyFilters();
    notifyListeners();
  }

  void setCategory(String? c) {
    categoryFilter = c;
    _applyFilters();
    notifyListeners();
  }

  void toggleOnlyFavorites() {
    onlyFavorites = !onlyFavorites;
    _applyFilters();
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      await _load();
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
  }

  Future<void> resetDbAndReload() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      await repo.resetFromCsv();
      await _load();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(Product p) async {
    try {
      await repo.toggleFavorite(p);
      await _load();
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
  }
}
