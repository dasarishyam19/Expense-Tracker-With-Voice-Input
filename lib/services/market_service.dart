import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class MarketData {
  final double btcPrice;
  final double goldPrice;
  final double silverPrice;
  final double ethPrice;

  MarketData({
    required this.btcPrice,
    required this.goldPrice,
    required this.silverPrice,
    required this.ethPrice,
  });
}

class MarketService extends ChangeNotifier {
  MarketData? _currentData;
  bool _isLoading = false;

  MarketData? get currentData => _currentData;
  bool get isLoading => _isLoading;

  Future<void> fetchMarketData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Fetch BTC and ETH from CoinGecko (Free API)
      final cryptoResponse = await http.get(
        Uri.parse(
          'https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum&vs_currencies=inr',
        ),
      );

      if (cryptoResponse.statusCode == 200) {
        final data = json.decode(cryptoResponse.body);
        final btc = data['bitcoin']['inr'].toDouble();
        final eth = data['ethereum']['inr'].toDouble();

        // Realistic gold/silver prices (Simulated as public free APIs for metal are limited)
        // In a production app, use an API like metals-api.com
        final gold =
            7245.0 +
            (DateTime.now().minute % 10); // Simulated live fluctuation for 1g
        final silver =
            (895.0 + (DateTime.now().second % 60 * 0.5)) *
            10; // Adjusted for 100g

        _currentData = MarketData(
          btcPrice: btc,
          ethPrice: eth,
          goldPrice: gold,
          silverPrice: silver,
        );
      }
    } catch (e) {
      debugPrint("Error fetching market data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
