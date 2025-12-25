class Product {
  final int? id; // DB için opsiyonel
  final String name;
  final String brand;
  final String category;
  final String ingredients;

  final double priceA101;
  final double priceBim;
  final double priceMigros;

  final bool isFavorite;

  const Product({
    this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.ingredients,
    this.priceA101 = 0.0,
    this.priceBim = 0.0,
    this.priceMigros = 0.0,
    this.isFavorite = false,
  });

  // UI’da “en ucuz market” göstermek için yardımcılar:
  Map<String, double> get marketPrices => {
    'A101': priceA101,
    'BIM': priceBim,
    'MIGROS': priceMigros,
  };
// en ucuzu bulma
  double get minPrice {
    final prices = marketPrices.values.where((p) => p > 0).toList();
    if (prices.isEmpty) return 0;
    prices.sort();
    return prices.first;
  }
// en ucuz marketin adını bulma
  String get cheapestMarket {
    if (minPrice == 0) return '-';
    final entry = marketPrices.entries
        .where((e) => e.value > 0)
        .reduce((a, b) => a.value <= b.value ? a : b);
    return entry.key;
  }

  Product copyWith({
    int? id,
    String? name,
    String? brand,
    String? category,
    String? ingredients,
    double? priceA101,
    double? priceBim,
    double? priceMigros,
    bool? isFavorite,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      ingredients: ingredients ?? this.ingredients,
      priceA101: priceA101 ?? this.priceA101,
      priceBim: priceBim ?? this.priceBim,
      priceMigros: priceMigros ?? this.priceMigros,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
