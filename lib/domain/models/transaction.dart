enum TransactionType {
  buy,
  sell,
  switchIn,
  switchOut,
}

class AssetTransaction {
  final String id;
  final String assetName;
  final TransactionType type;
  final DateTime date;
  final double amount;
  final double units;
  final double nav;
  final String description;

  const AssetTransaction({
    required this.id,
    required this.assetName,
    required this.type,
    required this.date,
    required this.amount,
    required this.units,
    required this.nav,
    this.description = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'assetName': assetName,
      'type': type.name,
      'date': date.toIso8601String(),
      'amount': amount,
      'units': units,
      'nav': nav,
      'description': description,
    };
  }

  factory AssetTransaction.fromJson(Map<String, dynamic> json) {
    return AssetTransaction(
      id: json['id'] as String,
      assetName: json['assetName'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.buy,
      ),
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toDouble(),
      units: (json['units'] as num).toDouble(),
      nav: (json['nav'] as num).toDouble(),
      description: json['description'] as String? ?? '',
    );
  }
}
