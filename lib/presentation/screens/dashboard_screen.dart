import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_colors.dart';
import '../dialogs/edit_asset_dialog.dart';
import '../providers/portfolio_provider.dart';
import '../widgets/allocation_chart_carousel.dart';
import '../widgets/asset_card.dart';
import '../widgets/portfolio_summary_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolio = ref.watch(portfolioProvider);
    final assetColors = AppColors.assetColorMap(portfolio.assets);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Folio',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            if (portfolio.isRefreshingNav)
              const Text(
                'Updating NAVs...',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              ),
          ],
        ),
        actions: [
          if (portfolio.isRefreshingNav)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Asset',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => const EditAssetDialog(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh NAVs',
            onPressed: portfolio.isRefreshingNav
                ? null
                : () async {
                    final updatedCount =
                        await ref.read(portfolioProvider.notifier).refreshNavs();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            updatedCount > 0
                                ? 'Updated NAV for $updatedCount fund${updatedCount == 1 ? '' : 's'}'
                                : 'Could not fetch latest NAVs',
                          ),
                        ),
                      );
                    }
                  },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(portfolioProvider.notifier).refreshNavs(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: PortfolioSummaryCard(portfolio: portfolio),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: AllocationChartCarousel(portfolio: portfolio),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Assets Breakdown',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkSlate,
                      ),
                    ),
                    Text(
                      '${portfolio.assets.length} items',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final asset = portfolio.assets[index];
                  return AssetCard(
                    asset: asset,
                    totalPortfolioValue: portfolio.totalValue,
                    weightColor: assetColors[asset.id],
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => EditAssetDialog(asset: asset),
                      );
                    },
                  );
                },
                childCount: portfolio.assets.length,
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 16),
            ),
          ],
        ),
      ),
    );
  }
}
