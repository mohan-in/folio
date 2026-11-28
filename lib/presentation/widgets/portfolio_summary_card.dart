import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/currency_formatter.dart';
import '../../core/date_formatter.dart';
import '../providers/portfolio_provider.dart';

/// Displays total portfolio value, equity/debt split, and last updated time.
class PortfolioSummaryCard extends StatelessWidget {
  final PortfolioState portfolio;

  const PortfolioSummaryCard({super.key, required this.portfolio});

  @override
  Widget build(BuildContext context) {
    final lastUpdated = portfolio.lastUpdated;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkSlate, AppColors.darkSlateDeep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOTAL PORTFOLIO VALUE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.formatInr(portfolio.totalValue),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  title: 'Equity MF',
                  value: CurrencyFormatter.formatInr(portfolio.equityValue),
                  sub: '${portfolio.equityPercentage.toStringAsFixed(1)}%',
                  color: AppColors.emerald,
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _MetricTile(
                    title: 'Debt & Others',
                    value: CurrencyFormatter.formatInr(portfolio.debtValue),
                    sub: '${portfolio.debtPercentage.toStringAsFixed(1)}%',
                    color: AppColors.lightBlue,
                  ),
                ),
              ),
            ],
          ),
          if (lastUpdated != null) ...[
            const SizedBox(height: 14),
            Text(
              'Last updated: ${AppDateFormatter.formatTimestamp(lastUpdated)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String title;
  final String value;
  final String sub;
  final Color color;

  const _MetricTile({
    required this.title,
    required this.value,
    required this.sub,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          sub,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}
