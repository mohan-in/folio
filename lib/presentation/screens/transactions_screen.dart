import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../../core/currency_formatter.dart';
import '../../core/date_formatter.dart';
import '../providers/portfolio_provider.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(portfolioProvider).transactions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mutual Fund Transactions'),
      ),
      body: transactions.isEmpty
          ? const Center(child: Text('No transactions found'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final tx = transactions[index];
                final isPositive = tx.amount >= 0;
                final accentColor = isPositive ? AppColors.emerald : Colors.red;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor:
                          isPositive ? AppColors.positiveBg : AppColors.negativeBg,
                      child: Icon(
                        isPositive ? Icons.arrow_downward : Icons.arrow_upward,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      tx.assetName,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${AppDateFormatter.formatShortDate(tx.date)} • Units: ${tx.units.toStringAsFixed(3)} @ ₹${tx.nav.toStringAsFixed(2)}',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        ),
                        if (tx.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            tx.description,
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          ),
                        ],
                      ],
                    ),
                    trailing: Text(
                      CurrencyFormatter.formatInr(tx.amount.abs()),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: accentColor,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
