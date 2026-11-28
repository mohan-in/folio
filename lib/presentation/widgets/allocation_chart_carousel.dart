import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../domain/models/asset.dart';
import '../providers/portfolio_provider.dart';
import 'allocation_donut_chart.dart';

/// Swipeable carousel of allocation pie charts for the dashboard card.
class AllocationChartCarousel extends StatefulWidget {
  final PortfolioState portfolio;

  const AllocationChartCarousel({super.key, required this.portfolio});

  @override
  State<AllocationChartCarousel> createState() => _AllocationChartCarouselState();
}

class _AllocationChartCarouselState extends State<AllocationChartCarousel> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildChartPages(widget.portfolio);

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pages[_currentPage].title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, size: 20),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: _currentPage > 0 ? () => _goToPage(_currentPage - 1) : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, size: 20),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: _currentPage < pages.length - 1
                          ? () => _goToPage(_currentPage + 1)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => pages[index].chart,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pages.length, (index) {
                final isActive = index == _currentPage;
                return GestureDetector(
                  onTap: () => _goToPage(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFF2563EB) : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  List<_ChartPage> _buildChartPages(PortfolioState portfolio) {
    final assets = portfolio.assets;

    final equityAssets = assets.where((a) => a.category == AssetCategory.equity).toList();
    final debtAssets = assets.where((a) => a.category == AssetCategory.debt).toList();

    final mutualFunds = assets.where((a) => a.type == AssetType.mutualFund).toList();
    final otherAssets = assets.where((a) => a.type != AssetType.mutualFund).toList();

    final nifty50Assets = assets.where((a) {
      final lower = a.name.toLowerCase();
      return a.id == 'uti_nifty_50' ||
          (lower.contains('nifty 50') && !lower.contains('next'));
    }).toList();
    final niftyNext50Assets = assets.where((a) {
      final lower = a.name.toLowerCase();
      return a.id == 'uti_nifty_next_50' || lower.contains('nifty next 50');
    }).toList();

    final sortedAssets = [...assets]
      ..sort((a, b) => b.currentValue.compareTo(a.currentValue));

    return [
      _ChartPage(
        title: 'All Assets',
        chart: AllocationDonutChart(
          showPercentageInLegend: false,
          slices: [
            for (var i = 0; i < sortedAssets.length; i++)
              AllocationSlice(
                label: sortedAssets[i].name,
                value: sortedAssets[i].currentValue,
                color: AppColors.chartPalette[i % AppColors.chartPalette.length],
              ),
          ],
        ),
      ),
      _ChartPage(
        title: 'Asset Allocation',
        chart: AllocationDonutChart(
          slices: [
            AllocationSlice(
              label: 'Equity',
              value: _sumValue(equityAssets),
              count: equityAssets.length,
              color: AppColors.emerald,
            ),
            AllocationSlice(
              label: 'Debt & Fixed',
              value: _sumValue(debtAssets),
              count: debtAssets.length,
              color: AppColors.blue,
            ),
          ],
        ),
      ),
      _ChartPage(
        title: 'UTI Nifty 50 vs Nifty Next 50',
        chart: AllocationDonutChart(
          emptyMessage: 'No Nifty 50 / Next 50 funds',
          slices: [
            AllocationSlice(
              label: 'Nifty 50',
              value: _sumValue(nifty50Assets),
              count: nifty50Assets.length,
              color: AppColors.sky,
            ),
            AllocationSlice(
              label: 'Nifty Next 50',
              value: _sumValue(niftyNext50Assets),
              count: niftyNext50Assets.length,
              color: AppColors.violet,
            ),
          ],
        ),
      ),
      _ChartPage(
        title: 'Mutual Funds vs Others',
        chart: AllocationDonutChart(
          slices: [
            AllocationSlice(
              label: 'Mutual Funds',
              value: _sumValue(mutualFunds),
              count: mutualFunds.length,
              color: AppColors.indigo,
            ),
            AllocationSlice(
              label: 'Others',
              value: _sumValue(otherAssets),
              count: otherAssets.length,
              color: AppColors.amber,
            ),
          ],
        ),
      ),
    ];
  }

  double _sumValue(List<PortfolioAsset> assets) {
    return assets.fold(0.0, (sum, item) => sum + item.currentValue);
  }
}

class _ChartPage {
  final String title;
  final Widget chart;

  const _ChartPage({required this.title, required this.chart});
}
