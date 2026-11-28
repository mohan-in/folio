import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/currency_formatter.dart';
import '../../core/date_formatter.dart';
import '../../domain/models/asset.dart';

class AssetCard extends StatelessWidget {
  final PortfolioAsset asset;
  final double totalPortfolioValue;
  final Color? weightColor;
  final VoidCallback onTap;

  const AssetCard({
    super.key,
    required this.asset,
    this.totalPortfolioValue = 0.0,
    this.weightColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEquity = asset.category == AssetCategory.equity;
    final badgeColor = isEquity ? AppColors.emerald : AppColors.blue;
    final barColor = weightColor ?? badgeColor;
    final weight = totalPortfolioValue > 0
        ? (asset.currentValue / totalPortfolioValue).clamp(0.0, 1.0)
        : 0.0;
    final weightPct = weight * 100;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      asset.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isEquity ? 'Equity' : 'Debt',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (asset.isMutualFund && asset.hasUnitHoldings)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Units: ${asset.units!.toStringAsFixed(3)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NAV: ₹${asset.nav!.toStringAsFixed(3)} • ${AppDateFormatter.formatShortNavDate(asset.lastUpdated)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      'Fixed',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.formatInr(asset.currentValue),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkSlate,
                        ),
                      ),
                      Text(
                        totalPortfolioValue > 0
                            ? '${CurrencyFormatter.formatCompactInr(asset.currentValue)} • ${weightPct.toStringAsFixed(1)}%'
                            : CurrencyFormatter.formatCompactInr(asset.currentValue),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (totalPortfolioValue > 0) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: weight,
                    minHeight: 4,
                    backgroundColor: barColor.withAlpha(25),
                    valueColor: AlwaysStoppedAnimation<Color>(barColor),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
