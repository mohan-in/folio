import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/asset.dart';
import '../../domain/models/transaction.dart';
import '../../data/local_portfolio_repository.dart';
import '../../data/nav_service.dart';

final portfolioRepoProvider = Provider<LocalPortfolioRepository>((ref) {
  throw UnimplementedError('Initialize portfolioRepoProvider before use');
});

final navServiceProvider = Provider<NavService>((ref) {
  return NavService();
});

class PortfolioState {
  final List<PortfolioAsset> assets;
  final List<AssetTransaction> transactions;
  final bool isRefreshingNav;
  final DateTime? lastNavSync;

  const PortfolioState({
    required this.assets,
    required this.transactions,
    this.isRefreshingNav = false,
    this.lastNavSync,
  });

  double get totalValue => assets.fold(0.0, (sum, item) => sum + item.currentValue);

  double get equityValue => assets
      .where((a) => a.category == AssetCategory.equity)
      .fold(0.0, (sum, item) => sum + item.currentValue);

  double get debtValue => assets
      .where((a) => a.category == AssetCategory.debt)
      .fold(0.0, (sum, item) => sum + item.currentValue);

  double get equityPercentage => totalValue > 0 ? (equityValue / totalValue) * 100 : 0;
  double get debtPercentage => totalValue > 0 ? (debtValue / totalValue) * 100 : 0;

  DateTime? get lastUpdated {
    if (lastNavSync != null) return lastNavSync;
    if (assets.isEmpty) return null;
    return assets
        .map((a) => a.lastUpdated)
        .reduce((a, b) => a.isAfter(b) ? a : b);
  }

  PortfolioState copyWith({
    List<PortfolioAsset>? assets,
    List<AssetTransaction>? transactions,
    bool? isRefreshingNav,
    DateTime? lastNavSync,
  }) {
    return PortfolioState(
      assets: assets ?? this.assets,
      transactions: transactions ?? this.transactions,
      isRefreshingNav: isRefreshingNav ?? this.isRefreshingNav,
      lastNavSync: lastNavSync ?? this.lastNavSync,
    );
  }
}

class PortfolioNotifier extends Notifier<PortfolioState> {
  late final LocalPortfolioRepository _repo;
  late final NavService _navService;
  bool _hasAutoRefreshedNavs = false;

  @override
  PortfolioState build() {
    _repo = ref.watch(portfolioRepoProvider);
    _navService = ref.watch(navServiceProvider);
    final assets = _repo.getAssets();
    final txs = _repo.getTransactions();

    if (!_hasAutoRefreshedNavs) {
      _hasAutoRefreshedNavs = true;
      Future.microtask(refreshNavs);
    }

    return PortfolioState(assets: assets, transactions: txs);
  }

  /// Fetches the latest NAV for all mutual funds with a scheme code and persists updates.
  Future<int> refreshNavs() async {
    if (state.isRefreshingNav) return 0;

    final schemeCodes = state.assets
        .where((a) => a.isMutualFund && a.schemeCode != null && a.schemeCode!.trim().isNotEmpty)
        .map((a) => a.schemeCode!.trim())
        .toSet();

    if (schemeCodes.isEmpty) return 0;

    state = state.copyWith(isRefreshingNav: true);
    var updatedCount = 0;

    try {
      final quotes = await _navService.fetchLatestNavs(schemeCodes);
      if (!ref.mounted) return 0;

      if (quotes.isNotEmpty) {
        final updatedAssets = state.assets.map((asset) {
          final code = asset.schemeCode?.trim();
          final quote = code != null ? quotes[code] : null;
          if (quote != null && asset.isMutualFund) {
            updatedCount++;
            return asset.copyWith(
              nav: quote.nav,
              lastUpdated: quote.date,
            );
          }
          return asset;
        }).toList();

        if (updatedCount > 0) {
          await _repo.saveAssets(updatedAssets);
          if (!ref.mounted) return updatedCount;
          state = state.copyWith(
            assets: updatedAssets,
            lastNavSync: DateTime.now(),
          );
        }
      }
      return updatedCount;
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isRefreshingNav: false);
      }
    }
  }

  Future<void> updateAsset(PortfolioAsset asset) async {
    await _repo.updateAsset(asset);
    state = state.copyWith(assets: _repo.getAssets());
  }

  Future<void> deleteAsset(String id) async {
    await _repo.deleteAsset(id);
    state = state.copyWith(assets: _repo.getAssets());
  }

  Future<void> addTransaction(AssetTransaction tx) async {
    await _repo.addTransaction(tx);
    state = state.copyWith(transactions: _repo.getTransactions());
  }
}

final portfolioProvider = NotifierProvider<PortfolioNotifier, PortfolioState>(() {
  return PortfolioNotifier();
});
