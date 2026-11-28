import 'dart:convert';
import 'package:http/http.dart' as http;

/// Latest NAV quote fetched for a mutual fund scheme.
class NavQuote {
  final double nav;
  final DateTime date;

  const NavQuote({
    required this.nav,
    required this.date,
  });
}

/// Fetches latest mutual fund NAVs from the public AMFI/MFAPI endpoint.
class NavService {
  static const Duration _requestTimeout = Duration(seconds: 10);

  final http.Client _client;

  NavService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches the latest NAV for a single [schemeCode]. Returns `null` on failure.
  Future<NavQuote?> fetchLatestNav(String schemeCode) async {
    final trimmed = schemeCode.trim();
    if (trimmed.isEmpty) return null;

    try {
      final uri = Uri.parse('https://api.mfapi.in/mf/$trimmed/latest');
      final response = await _client.get(uri).timeout(_requestTimeout);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['status'] != 'SUCCESS') return null;

      final data = decoded['data'];
      if (data is! List || data.isEmpty) return null;

      final latest = data.first;
      if (latest is! Map<String, dynamic>) return null;

      final nav = double.tryParse(latest['nav']?.toString() ?? '');
      if (nav == null || nav <= 0) return null;

      final date = _parseDdMmYyyy(latest['date']?.toString()) ?? DateTime.now();
      return NavQuote(nav: nav, date: date);
    } catch (_) {
      return null;
    }
  }

  /// Fetches latest NAVs for all unique [schemeCodes] in parallel.
  Future<Map<String, NavQuote>> fetchLatestNavs(Iterable<String> schemeCodes) async {
    final uniqueCodes = schemeCodes
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    if (uniqueCodes.isEmpty) return {};

    final quotes = await Future.wait(uniqueCodes.map(fetchLatestNav));
    final result = <String, NavQuote>{};
    for (var i = 0; i < uniqueCodes.length; i++) {
      final quote = quotes[i];
      if (quote != null) {
        result[uniqueCodes[i]] = quote;
      }
    }
    return result;
  }

  DateTime? _parseDdMmYyyy(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }
}
