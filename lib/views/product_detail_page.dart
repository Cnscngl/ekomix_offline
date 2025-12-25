import 'package:flutter/material.dart';
import '../core/risk_analyzer.dart';
import '../models/product.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // kenarlık rengi burda (detay ekranı)
    final risk = RiskAnalyzer.analyze(product.ingredients);

    String riskTitle() {
      switch (risk.level) {
        case RiskLevel.high:
          return 'Yüksek Risk';
        case RiskLevel.medium:
          return 'Orta Risk';
        case RiskLevel.low:
          return 'Düşük Risk';
        case RiskLevel.unknown:
          return 'Bilinmiyor';
      }
    }

    Color riskColor() {
      switch (risk.level) {
        case RiskLevel.high:
          return Colors.red;
        case RiskLevel.medium:
          return Colors.orange;
        case RiskLevel.low:
          return Colors.green;
        case RiskLevel.unknown:
          return Theme.of(context).dividerColor;
      }
    }

    Widget priceRow(String market, double price, String cheapest) {
      final isCheapest = (market == cheapest) && price > 0;
      final muted = Theme.of(context).hintColor;

      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                market,
                style: TextStyle(
                  fontWeight: isCheapest ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            Text(
              price <= 0 ? '-' : '${price.toStringAsFixed(2)} ₺',
              style: TextStyle(
                color: price <= 0 ? muted : null,
                fontWeight: isCheapest ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            if (isCheapest) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.green.withOpacity(0.12),
                  border: Border.all(color: Colors.green.withOpacity(0.35)),
                ),
                child: const Text(
                  'En ucuz',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: riskColor().withOpacity(0.7), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${product.brand} • ${product.category}',
                  style: TextStyle(color: Theme.of(context).hintColor),
                ),
                const SizedBox(height: 8),
                Text(
                  'Risk Durumu: ${riskTitle()}',
                  style: TextStyle(fontWeight: FontWeight.w700, color: riskColor()),
                ),
                const SizedBox(height: 10),
                Text(
                  product.minPrice == 0
                      ? 'Fiyat bilgisi eksik'
                      : 'En ucuz: ${product.cheapestMarket} • ${product.minPrice.toStringAsFixed(2)} ₺',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),

                const SizedBox(height: 12),
                const Text('Market Fiyatları', style: TextStyle(fontWeight: FontWeight.w800)),
                priceRow('A101', product.priceA101, product.cheapestMarket),
                priceRow('BIM', product.priceBim, product.cheapestMarket),
                priceRow('MIGROS', product.priceMigros, product.cheapestMarket),
              ],
            ),
          ),

          const SizedBox(height: 16),
          const Text('İçindekiler', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.6),
            ),
            child: SelectionArea(
              child: Text(
                product.ingredients.trim().isEmpty
                    ? 'İçerik bilgisi bulunamadı.'
                    : product.ingredients,
              ),
            ),
          ),

          const SizedBox(height: 16),
          const Text('Neden Riskli?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...risk.reasons.map(
                (r) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: riskColor())),
                  Expanded(child: Text(r)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
