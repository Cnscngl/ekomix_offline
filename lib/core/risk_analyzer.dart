class RiskResult {
  final RiskLevel level;
  final List<String> reasons;
  const RiskResult(this.level, this.reasons);
}

enum RiskLevel { low, medium, high, unknown }

class RiskAnalyzer {
  static RiskResult analyze(String ingredientsRaw) {
    final ing0 = ingredientsRaw.trim();
    if (ing0.isEmpty) {
      return const RiskResult(RiskLevel.unknown, ['İçerik bilgisi bulunamadı.']);
    }

    final ing = _normalize(ing0);

    final reasons = <String>{}; // duplicate engelle

    //  HIGH
    final highContains = <String, String>{
      // Kozmetik
      'methylisothiazolinone': 'Methylisothiazolinone (MIT) içeriyor (alerjen/iritan olabilir).',
      'methylchloroisothiazolinone': 'MCI içeriyor (alerjen/iritan olabilir).',
      'dmdm hydantoin': 'DMDM Hydantoin içeriyor (formaldehit salıcı olabilir).',
      'formaldehyde': 'Formaldehit / formaldehit türevi içeriyor.',
      'triclosan': 'Triclosan içeriyor (tartışmalı antibakteriyel).',

      // Gıda
      'sodyum nitrit': 'Sodyum nitrit içeriyor.',
      'monosodyum glutamat': 'Monosodyum glutamat (MSG) içeriyor.',
      'msg': 'MSG (Monosodyum glutamat) içeriyor.',
      'aspartam': 'Aspartam içeriyor.',
      'acesulfame k': 'Acesulfame-K içeriyor.',
      'tartrazin': 'Tartrazin içeriyor.',
    };

    // E-kodları farklı yazımlarla gelebilir: E250 / E-250 / e 250
    final highECodes = <String, String>{
      'e250': 'E250 (Sodyum nitrit) içeriyor.',
      'e621': 'E621 (MSG) içeriyor.',
      'e102': 'E102 (Tartrazin) içeriyor.',
    };

    // ✅ MEDIUM
    final mediumContains = <String, String>{
      // Kozmetik
      'sodium laureth sulfate': 'Sodium Laureth Sulfate (SLES) içeriyor (kurutucu/iritan olabilir).',
      'sodium lauryl sulfate': 'Sodium Lauryl Sulfate (SLS) içeriyor (iritan olabilir).',
      'phenoxyethanol': 'Phenoxyethanol içeriyor (hassasiyeti olanlarda sorun çıkarabilir).',
      'alcohol denat': 'Alcohol Denat. içeriyor (kurutucu olabilir).',
      'parfum': 'Parfüm içeriyor (hassas ciltte iritasyon yapabilir).',
      'fragrance': 'Fragrance/Parfüm içeriyor (hassas ciltte iritasyon yapabilir).',

      // Gıda
      'palm': 'Palm yağı içeriyor.',
      'palmiye': 'Palmiye yağı içeriyor.',
      'glikoz surubu': 'Glikoz şurubu içeriyorğı içeriyor.',
      'fruktoz surubu': 'Fruktoz şurubu içeriyor.',
      'renklendirici': 'Renklendirici içeriyor.',
      'koruyucu': 'Koruyucu içeriyor.',
      'aroma verici': 'Aroma verici içeriyor.',
      'aroma': 'Aroma içeriyor.',
      'emulgator': 'Emülgatör içeriyor.',
      'emülgatör': 'Emülgatör içeriyor.',
    };

    // Bu kelimeler çok genel; tek başına risk “medium” şişirmesin diye
    // sadece başka tetikleyiciyle birlikteyse reason olarak ekleyeceğiz.
    final softFlags = <String, String>{
      'seker': 'Şeker içeriyor (yüksek tüketimde riskli olabilir).',
      'tuz': 'Tuz içeriyor (yüksek tüketimde riskli olabilir).',
    };

    // PEG gibi prefix bazlı tetikleyiciler (PEG-40, PEG/PPG-18/18 vb.)
    final mediumPrefix = <String, String>{
      'peg': 'PEG türevleri içeriyor.',
      'ppg': 'PPG türevleri içeriyor.',
      'paraben': 'Paraben türevi içeriyor.',
    };

    bool hasHigh = false;
    bool hasMed = false;

    // 1) high (contains)
    for (final e in highContains.entries) {
      if (ing.contains(_normalize(e.key))) {
        reasons.add(e.value);
        hasHigh = true;
      }
    }

    // 2) high (E-codes)
    for (final e in highECodes.entries) {
      if (_hasECode(ing, e.key)) {
        reasons.add(e.value);
        hasHigh = true;
      }
    }

    // 3) medium (contains)
    for (final e in mediumContains.entries) {
      if (ing.contains(_normalize(e.key))) {
        reasons.add(e.value);
        hasMed = true;
      }
    }

    // 4) medium (prefix-like)
    if (_hasTokenStartingWith(ing, 'peg')) {
      reasons.add(mediumPrefix['peg']!);
      hasMed = true;
    }
    if (_hasTokenStartingWith(ing, 'ppg')) {
      reasons.add(mediumPrefix['ppg']!);
      hasMed = true;
    }
    if (ing.contains('paraben')) {
      reasons.add(mediumPrefix['paraben']!);
      hasMed = true;
    }

    // 5) soft flags (şeker/tuz)
    final hasOther = hasHigh || hasMed;
    for (final e in softFlags.entries) {
      if (ing.contains(_normalize(e.key)) && hasOther) {
        reasons.add(e.value);
      }
    }

    if (hasHigh) return RiskResult(RiskLevel.high, reasons.toList());
    if (hasMed) return RiskResult(RiskLevel.medium, reasons.toList());

    return const RiskResult(RiskLevel.low, ['Belirgin risk tetikleyicisi bulunmadı.']);
  }

  // Türkçe karakter + gereksiz işaretleri normalize et
  static String _normalize(String s) {
    return s
        .toLowerCase()
        .replaceAll('ş', 's')
        .replaceAll('ı', 'i')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // E250 / E-250 / e 250 yakala
  static bool _hasECode(String ingNorm, String ecodeNorm) {
    // ecodeNorm örn: "e250"
    final numPart = ecodeNorm.replaceAll('e', '');
    final patterns = <RegExp>[
      RegExp(r'\be' + numPart + r'\b'),      // e250
      RegExp(r'\be-' + numPart + r'\b'),     // e-250
      RegExp(r'\be\s+' + numPart + r'\b'),   // e 250
    ];
    return patterns.any((p) => p.hasMatch(ingNorm));
  }

  // token bazlı prefix kontrolü (peg-40 => peg)
  static bool _hasTokenStartingWith(String ingNorm, String prefix) {
    final tokens = ingNorm.split(RegExp(r'[^a-z0-9]+')).where((t) => t.isNotEmpty);
    for (final t in tokens) {
      if (t.startsWith(prefix)) return true;
    }
    return false;
  }
}
