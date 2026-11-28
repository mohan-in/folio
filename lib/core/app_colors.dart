import 'package:flutter/material.dart';
import '../domain/models/asset.dart';

/// Shared color palette used across the portfolio tracker UI.
abstract final class AppColors {
  static const primary = Color(0xFF2563EB);
  static const scaffoldBg = Color(0xFFF8FAFC);
  static const darkSlate = Color(0xFF1E293B);
  static const darkSlateDeep = Color(0xFF0F172A);

  static const emerald = Color(0xFF10B981);
  static const blue = Color(0xFF3B82F6);
  static const lightBlue = Color(0xFF60A5FA);
  static const indigo = Color(0xFF6366F1);
  static const amber = Color(0xFFF59E0B);
  static const violet = Color(0xFF8B5CF6);
  static const sky = Color(0xFF0EA5E9);
  static const pink = Color(0xFFEC4899);
  static const teal = Color(0xFF14B8A6);

  static const positiveBg = Color(0xFFECFDF5);
  static const negativeBg = Color(0xFFFEF2F2);
  static const errorText = Color(0xFFFCA5A5);

  static const List<Color> chartPalette = [
    emerald,
    blue,
    indigo,
    amber,
    violet,
    sky,
    pink,
    teal,
  ];

  /// Maps each asset ID to its consistent slice/weight color ordered by value descending.
  static Map<String, Color> assetColorMap(List<PortfolioAsset> assets) {
    final sorted = [...assets]
      ..sort((a, b) => b.currentValue.compareTo(a.currentValue));
    return {
      for (var i = 0; i < sorted.length; i++)
        sorted[i].id: chartPalette[i % chartPalette.length],
    };
  }
}
