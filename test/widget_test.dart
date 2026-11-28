import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_tracker/core/currency_formatter.dart';
import 'package:portfolio_tracker/domain/models/asset.dart';

void main() {
  test('CurrencyFormatter formats Indian Rupee correctly', () {
    expect(CurrencyFormatter.formatCompactInr(16862198), '₹1.69 Cr');
    expect(CurrencyFormatter.formatCompactInr(8053890), '₹80.54 L');
    expect(CurrencyFormatter.formatCompactInr(300000), '₹3.00 L');
  });

  test('PortfolioAsset computes correct current value', () {
    final asset = PortfolioAsset(
      id: 'test',
      name: 'UTI Nifty 50 Index Fund',
      category: AssetCategory.equity,
      type: AssetType.mutualFund,
      units: 45094.999,
      nav: 178.598,
      lastUpdated: DateTime.now(),
    );

    expect(asset.currentValue, closeTo(45094.999 * 178.598, 0.01));
  });
}
