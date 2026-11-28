import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfolio_tracker/data/local_portfolio_repository.dart';
import 'package:portfolio_tracker/data/nav_service.dart';
import 'package:portfolio_tracker/domain/models/asset.dart';
import 'package:portfolio_tracker/presentation/providers/portfolio_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NavService', () {
    test('parses latest NAV quote from MFAPI response', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), 'https://api.mfapi.in/mf/120716/latest');
        return http.Response(
          jsonEncode({
            'status': 'SUCCESS',
            'data': [
              {'date': '27-11-2026', 'nav': '180.41000'},
            ],
          }),
          200,
        );
      });

      final service = NavService(client: client);
      final quote = await service.fetchLatestNav('120716');

      expect(quote, isNotNull);
      expect(quote!.nav, closeTo(180.41, 0.0001));
      expect(quote.date, DateTime(2026, 11, 27));
    });

    test('returns null on HTTP error without throwing', () async {
      final client = MockClient((_) async => http.Response('Server Error', 500));
      final service = NavService(client: client);
      final quote = await service.fetchLatestNav('120716');

      expect(quote, isNull);
    });
  });

  group('PortfolioNotifier auto NAV refresh', () {
    test('refreshes mutual fund NAVs automatically when initialized', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = await LocalPortfolioRepository.create();

      final mockClient = MockClient((request) async {
        final code = request.url.pathSegments[1];
        final navByCode = {
          '120716': '180.41000',
          '143341': '27.02850',
          '120304': '471.79570',
        };
        return http.Response(
          jsonEncode({
            'status': 'SUCCESS',
            'data': [
              {'date': '28-11-2026', 'nav': navByCode[code] ?? '100.0'},
            ],
          }),
          200,
        );
      });

      final container = ProviderContainer(
        overrides: [
          portfolioRepoProvider.overrideWithValue(repo),
          navServiceProvider.overrideWithValue(NavService(client: mockClient)),
        ],
      );
      addTearDown(container.dispose);

      // Reading the provider triggers build() and schedules the startup NAV refresh.
      container.read(portfolioProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(portfolioProvider);
      expect(state.isRefreshingNav, isFalse);

      final nifty50 = state.assets.firstWhere((a) => a.id == 'uti_nifty_50');
      final next50 = state.assets.firstWhere((a) => a.id == 'uti_nifty_next_50');
      final liquid = state.assets.firstWhere((a) => a.id == 'uti_liquid');

      expect(nifty50.nav, closeTo(180.41, 0.0001));
      expect(next50.nav, closeTo(27.0285, 0.0001));
      expect(liquid.nav, closeTo(471.7957, 0.0001));

      // Verify updated NAVs are persisted to repository.
      final persistedNifty50 = repo.getAssets().firstWhere((a) => a.id == 'uti_nifty_50');
      expect(persistedNifty50.nav, closeTo(180.41, 0.0001));
    });

    test('keeps cached NAVs when network fails', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = await LocalPortfolioRepository.create();

      final failingClient = MockClient((_) async => throw Exception('No internet'));

      final container = ProviderContainer(
        overrides: [
          portfolioRepoProvider.overrideWithValue(repo),
          navServiceProvider.overrideWithValue(NavService(client: failingClient)),
        ],
      );
      addTearDown(container.dispose);

      container.read(portfolioProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(portfolioProvider);
      expect(state.isRefreshingNav, isFalse);
      final nifty50 = state.assets.firstWhere((a) => a.id == 'uti_nifty_50');
      expect(nifty50.nav, closeTo(178.598, 0.0001));
    });

    test('backfills schemeCode for previously persisted assets', () async {
      final legacyAsset = PortfolioAsset(
        id: 'uti_nifty_50',
        name: 'UTI Nifty 50 Index Fund',
        category: AssetCategory.equity,
        type: AssetType.mutualFund,
        units: 45094.999,
        nav: 178.598,
        lastUpdated: DateTime(2026, 11, 23),
      );
      SharedPreferences.setMockInitialValues({
        'portfolio_seeded_v1': true,
        'portfolio_assets_v1': jsonEncode([legacyAsset.toJson()]),
      });

      final repo = await LocalPortfolioRepository.create();
      final assets = repo.getAssets();
      expect(assets.single.schemeCode, '120716');
    });
  });
}
