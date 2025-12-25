import 'package:flutter/services.dart' show rootBundle;
import '../models/product.dart';

class ProductCsvLoader {
  static Future<List<Product>> load({
    String assetPath = 'assets/products.csv',
  }) async {
    final raw0 = await rootBundle.loadString(assetPath);

    // BOM temizle
    final raw = raw0.startsWith('\uFEFF') ? raw0.substring(1) : raw0;

    final lines = raw
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (lines.isEmpty) return [];

    const delim = ','; // senin dosya virgüllü

    // Header kesin var: name,brand,category,priceA101,priceBim,priceMigros,ingredients
    final header = _parseLine(lines.first, delim).map((e) => e.trim().toLowerCase()).toList();
    final looksLikeHeader = header.isNotEmpty && header.first == 'name';
    final startIndex = looksLikeHeader ? 1 : 0;

    final products = <Product>[];

    for (int i = startIndex; i < lines.length; i++) {
      final cols = _parseLine(lines[i], delim).map((e) => e.trim()).toList();
      if (cols.length < 3) continue;

      final name = cols[0];
      if (name.isEmpty) continue;

      final brand = cols.length > 1 ? cols[1] : '';
      final category = cols.length > 2 ? cols[2] : '';

      final priceA101 = cols.length > 3 ? _toDouble(cols[3]) : 0.0;
      final priceBim = cols.length > 4 ? _toDouble(cols[4]) : 0.0;
      final priceMigros = cols.length > 5 ? _toDouble(cols[5]) : 0.0;

      // ingredients son kolon; bazen ekstra kolon oluşursa birleştir
      final ingredients = cols.length > 6 ? cols.sublist(6).join(delim) : '';

      products.add(Product(
        name: name,
        brand: brand,
        category: category,
        ingredients: ingredients,
        priceA101: priceA101,
        priceBim: priceBim,
        priceMigros: priceMigros,
      ));
    }

    // ignore: avoid_print
    print('CSV parsed products=${products.length}');
    if (products.isNotEmpty) {
      final p = products.first;
      // ignore: avoid_print
      print('SAMPLE => ${p.name} | ${p.brand} | ${p.category} | '
          'A101=${p.priceA101} BIM=${p.priceBim} MIGROS=${p.priceMigros}');
    }

    return products;
  }

  /// Senin dosyada satır bazen şöyle geliyor:
  /// "a,b,c,12,34,56,""icerik,icerik"""
  /// -> dış tırnakları kırpıyoruz, "" -> " yapıyoruz, sonra gerçek CSV parse.
  static List<String> _parseLine(String line, String delimiter) {
    var s = line.trim();

    // Satır dıştan tamamen tırnaklıysa kırp
    if (s.length >= 2 && s.startsWith('"') && s.endsWith('"')) {
      s = s.substring(1, s.length - 1);
    }

    // CSV escape: "" => "
    s = s.replaceAll('""', '"');

    // Artık standart CSV parse (quoted fields destekli)
    return _splitCsvStandard(s, delimiter);
  }

  static List<String> _splitCsvStandard(String line, String delimiter) {
    final out = <String>[];
    final sb = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final ch = line[i];

      if (ch == '"') {
        inQuotes = !inQuotes;
        continue;
      }

      if (!inQuotes && ch == delimiter) {
        out.add(sb.toString());
        sb.clear();
      } else {
        sb.write(ch);
      }
    }
    out.add(sb.toString());
    return out;
  }

  static double _toDouble(String s) {
    final cleaned = s
        .trim()
        .replaceAll('₺', '')
        .replaceAll('TL', '')
        .replaceAll('tl', '')
        .replaceAll(' ', '');
    if (cleaned.isEmpty) return 0.0;

    // 21,90 -> 21.90 (senin fiyatlar 14.50 gibi noktalı ama yine de güvenli)
    final normalized = cleaned.replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0.0;
  }
}
