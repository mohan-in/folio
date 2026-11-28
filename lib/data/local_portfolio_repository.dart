import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/asset.dart';
import '../../domain/models/transaction.dart';

class LocalPortfolioRepository {
  static const String _assetsKey = 'portfolio_assets_v1';
  static const String _transactionsKey = 'portfolio_transactions_v1';
  static const String _isInitializedKey = 'portfolio_seeded_v1';
  static const String _initialAssetsPath = 'assets/initial_assets.json';
  static const String _initialTransactionsPath = 'assets/initial_transactions.json';

  /// Default AMFI/MFAPI scheme codes for the seeded Direct Plan Growth funds.
  static const Map<String, String> defaultSchemeCodes = {
    'uti_nifty_50': '120716',
    'uti_nifty_next_50': '143341',
    'uti_liquid': '120304',
  };

  final SharedPreferences _prefs;
  final AssetBundle _bundle;

  LocalPortfolioRepository(this._prefs, {AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  static Future<LocalPortfolioRepository> create({AssetBundle? bundle}) async {
    final prefs = await SharedPreferences.getInstance();
    final repo = LocalPortfolioRepository(prefs, bundle: bundle);
    await repo._ensureInitialData();
    return repo;
  }

  Future<void> _ensureInitialData() async {
    final initialized = _prefs.getBool(_isInitializedKey) ?? false;
    if (!initialized) {
      final assetsRaw = await _bundle.loadString(_initialAssetsPath);
      final transactionsRaw = await _bundle.loadString(_initialTransactionsPath);

      final initialAssets = (jsonDecode(assetsRaw) as List<dynamic>)
          .map((e) => PortfolioAsset.fromJson(e as Map<String, dynamic>))
          .toList();
      final sampleTransactions = (jsonDecode(transactionsRaw) as List<dynamic>)
          .map((e) => AssetTransaction.fromJson(e as Map<String, dynamic>))
          .toList();

      await saveAssets(initialAssets);
      await saveTransactions(sampleTransactions);
      await _prefs.setBool(_isInitializedKey, true);
    } else {
      await _backfillSchemeCodes();
    }
  }

  Future<void> _backfillSchemeCodes() async {
    final assets = getAssets();
    var changed = false;
    final updated = assets.map((asset) {
      final defaultCode = defaultSchemeCodes[asset.id];
      if (defaultCode != null && (asset.schemeCode == null || asset.schemeCode!.isEmpty)) {
        changed = true;
        return asset.copyWith(schemeCode: defaultCode);
      }
      return asset;
    }).toList();

    if (changed) {
      await saveAssets(updated);
    }
  }

  List<PortfolioAsset> getAssets() {
    final raw = _prefs.getString(_assetsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => PortfolioAsset.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAssets(List<PortfolioAsset> assets) async {
    final raw = jsonEncode(assets.map((e) => e.toJson()).toList());
    await _prefs.setString(_assetsKey, raw);
  }

  Future<void> updateAsset(PortfolioAsset asset) async {
    final list = getAssets();
    final idx = list.indexWhere((e) => e.id == asset.id);
    if (idx != -1) {
      list[idx] = asset;
    } else {
      list.add(asset);
    }
    await saveAssets(list);
  }

  Future<void> deleteAsset(String id) async {
    final list = getAssets();
    list.removeWhere((e) => e.id == id);
    await saveAssets(list);
  }

  List<AssetTransaction> getTransactions() {
    final raw = _prefs.getString(_transactionsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => AssetTransaction.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTransactions(List<AssetTransaction> txs) async {
    final raw = jsonEncode(txs.map((e) => e.toJson()).toList());
    await _prefs.setString(_transactionsKey, raw);
  }

  Future<void> addTransaction(AssetTransaction tx) async {
    final list = getTransactions();
    list.insert(0, tx);
    await saveTransactions(list);
  }
}
