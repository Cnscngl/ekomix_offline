import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/risk_analyzer.dart';
import '../viewmodels/home_vm.dart';
import 'product_detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeVM>();
    // risk rengini hesaplar.
    Color riskColorFromIngredients(String ingredients) {
      final r = RiskAnalyzer.analyze(ingredients).level;
      switch (r) {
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

    return Scaffold(
      appBar: AppBar(
        title: Text('EkoMix (DB: ${vm.dbTotal})'),
        actions: [
          IconButton(
            tooltip: 'Favoriler',
            onPressed: vm.toggleOnlyFavorites,
            icon: Icon(vm.onlyFavorites ? Icons.favorite : Icons.favorite_border),
          ),
          IconButton(
            tooltip: 'DB Sıfırla + CSV’den Yenile',
            icon: const Icon(Icons.restart_alt),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Yeniden Yükle'),
                  content: const Text('Veritabanı silinip CSV’den yeniden oluşturulacak. Emin misin?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Evet')),
                  ],
                ),
              );
              if (ok == true) {
                await vm.resetDbAndReload();
              }
            },
          ),
          IconButton(
            tooltip: 'Yenile',
            onPressed: vm.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              onChanged: vm.setQuery,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Ürün / marka / kategori ara…',
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Tümü'),
                      selected: vm.categoryFilter == null,
                      onSelected: (_) => vm.setCategory(null),
                    ),
                  ),

                  ...(() {
                    final cats = vm.categories;

                    // Kullanıcının alışverişte filtreleyeceği mantıklı sıra
                    final preferredOrder = <String>[
                      'Temizlik',
                      'Kişisel Bakım',
                      'Ağız Bakım',
                      'Bebek',
                      'İçecek',
                      'Çay',
                      'Bitki Çayı',
                      'Kahvaltılık',
                      'Süt',
                      'Süt Ürünü',
                      'Sütlü Tatlı',
                      'Peynir',
                      'Et Ürünü',
                      'Şarküteri',
                      'Dondurulmuş',
                      'Konserve',
                      'Hazır Yemek',
                      'Atıştırmalık',
                      'Çikolata',
                      'Bisküvi',
                      'Kek',
                      'Şekerleme',
                      'Sakız',
                      'Bakliyat',
                      'Un',
                      'Yağ',
                      'Sos',
                      'Baharat',
                      'Bal',
                      'Reçel',
                      'Pekmez',
                      'Katkı',
                      'Helva',
                    ];

                    final orderedCats = <String>[
                      ...preferredOrder.where(cats.contains),
                      ...cats.where((c) => !preferredOrder.contains(c)),
                    ];

                    return orderedCats.map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: vm.categoryFilter == c,
                        onSelected: (_) => vm.setCategory(c),
                      ),
                    ));
                  })(),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: vm.items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final p = vm.items[i];
                 // renk kartının kenarlığını kullanır. (Liste ekranı)
                  final borderColor = riskColorFromIngredients(p.ingredients).withOpacity(0.55);

                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ProductDetailPage(product: p)),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor, width: 2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Theme.of(context).colorScheme.primaryContainer,
                            ),
                            child: Text(
                              (p.brand.isNotEmpty ? p.brand[0] : '?').toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text('${p.brand} • ${p.category}',
                                    style: TextStyle(color: Theme.of(context).hintColor)),
                                const SizedBox(height: 8),
                                Text(
                                  p.minPrice == 0
                                      ? 'Fiyat bilgisi eksik'
                                      : 'En ucuz: ${p.cheapestMarket} • ${p.minPrice.toStringAsFixed(2)} ₺',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'A101: ${p.priceA101 > 0 ? p.priceA101.toStringAsFixed(2) : '-'}  •  '
                                      'BİM: ${p.priceBim > 0 ? p.priceBim.toStringAsFixed(2) : '-'}  •  '
                                      'Migros: ${p.priceMigros > 0 ? p.priceMigros.toStringAsFixed(2) : '-'}',
                                  style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: p.isFavorite ? 'Favoriden çıkar' : 'Favorilere ekle',
                            onPressed: () async {
                              await vm.toggleFavorite(p);
                            },
                            icon: Icon(
                              p.isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: p.isFavorite ? Colors.red : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
