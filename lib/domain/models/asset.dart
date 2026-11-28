enum AssetCategory {
  equity,
  debt,
}

enum AssetType {
  mutualFund,
  epf,
  ppf,
  fixedDeposit,
  other,
}

class PortfolioAsset {
  final String id;
  final String name;
  final AssetCategory category;
  final AssetType type;
  final double? units;
  final double? nav;
  final String? schemeCode;
  final double manualValue;
  final String? note;
  final DateTime lastUpdated;

  const PortfolioAsset({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
    this.units,
    this.nav,
    this.schemeCode,
    this.manualValue = 0.0,
    this.note,
    required this.lastUpdated,
  });

  bool get hasUnitHoldings => units != null && nav != null && units! > 0;

  double get currentValue {
    if (hasUnitHoldings) {
      return units! * nav!;
    }
    return manualValue;
  }

  bool get isMutualFund => type == AssetType.mutualFund;

  PortfolioAsset copyWith({
    String? id,
    String? name,
    AssetCategory? category,
    AssetType? type,
    double? units,
    double? nav,
    String? schemeCode,
    double? manualValue,
    String? note,
    DateTime? lastUpdated,
  }) {
    return PortfolioAsset(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      type: type ?? this.type,
      units: units ?? this.units,
      nav: nav ?? this.nav,
      schemeCode: schemeCode ?? this.schemeCode,
      manualValue: manualValue ?? this.manualValue,
      note: note ?? this.note,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'type': type.name,
      'units': units,
      'nav': nav,
      'schemeCode': schemeCode,
      'manualValue': manualValue,
      'note': note,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory PortfolioAsset.fromJson(Map<String, dynamic> json) {
    return PortfolioAsset(
      id: json['id'] as String,
      name: json['name'] as String,
      category: AssetCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => AssetCategory.equity,
      ),
      type: AssetType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AssetType.mutualFund,
      ),
      units: (json['units'] as num?)?.toDouble(),
      nav: (json['nav'] as num?)?.toDouble(),
      schemeCode: json['schemeCode'] as String?,
      manualValue: (json['manualValue'] as num?)?.toDouble() ?? 0.0,
      note: json['note'] as String?,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : DateTime.now(),
    );
  }
}
