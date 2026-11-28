import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// A single slice in an [AllocationDonutChart].
class AllocationSlice {
  final String label;
  final double value;
  final int? count;
  final Color color;

  const AllocationSlice({
    required this.label,
    required this.value,
    this.count,
    required this.color,
  });
}

/// Reusable donut chart with side legend for portfolio allocation breakdowns.
class AllocationDonutChart extends StatelessWidget {
  final List<AllocationSlice> slices;
  final String emptyMessage;
  final bool showPercentageInLegend;

  const AllocationDonutChart({
    super.key,
    required this.slices,
    this.emptyMessage = 'No asset data',
    this.showPercentageInLegend = true,
  });

  @override
  Widget build(BuildContext context) {
    final total = slices.fold<double>(0.0, (sum, s) => sum + s.value);
    if (total <= 0) {
      return SizedBox(
        height: 180,
        child: Center(child: Text(emptyMessage)),
      );
    }

    final nonZeroSlices = slices.where((s) => s.value > 0).toList();

    return SizedBox(
      height: 180,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 46,
                startDegreeOffset: -90,
                sections: nonZeroSlices.map((slice) {
                  final pct = (slice.value / total) * 100;
                  return PieChartSectionData(
                    color: slice.color,
                    value: slice.value,
                    title: pct >= 5 ? '${pct.toStringAsFixed(0)}%' : '',
                    radius: 36,
                    titleStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < slices.length; i++) ...[
                    if (i > 0) SizedBox(height: slices.length > 3 ? 8 : 16),
                    _buildLegendItem(
                      color: slices[i].color,
                      label: slices[i].label,
                      percentage: (slices[i].value / total) * 100,
                      count: slices[i].count,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required double percentage,
    int? count,
  }) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                showPercentageInLegend
                    ? '$label (${percentage.toStringAsFixed(1)}%)'
                    : label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
              ),
              if (count != null)
                Text(
                  '$count ${count == 1 ? 'asset' : 'assets'}',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
