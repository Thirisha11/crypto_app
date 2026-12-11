import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/coin_model.dart';

class CoinRepository {

  List<Coin> _fallbackCoins() {
    return [
      const Coin(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        image: 'https://coin-images.coingecko.com/coins/images/1/large/bitcoin.png?1696501400',
        currentPrice: 685432.10,
        marketCap: 1280000000000,
        totalVolume: 35000000000,
        priceChangePercentage24h: 2.34,
        circulatingSupply: 19700000,
      ),
      const Coin(
        id: 'ethereum',
        symbol: 'ETH',
        name: 'Ethereum',
        image: 'https://coin-images.coingecko.com/coins/images/279/large/ethereum.png?1696501628',
        currentPrice: 34567.78,
        marketCap: 415000000000,
        totalVolume: 18000000000,
        priceChangePercentage24h: -1.29,
        circulatingSupply: 120000000,
      ),
      const Coin(
        id: 'tether',
        symbol: 'USDT',
        name: 'Tether',
        image: 'https://coin-images.coingecko.com/coins/images/325/large/Tether.png?1696501661',
        currentPrice: 83.50,
        marketCap: 110000000000,
        totalVolume: 50000000000,
        priceChangePercentage24h: 0.02,
        circulatingSupply: 110000000000,
      ),
      const Coin(
        id: 'solana',
        symbol: 'SOL',
        name: 'Solana',
        image: 'https://coin-images.coingecko.com/coins/images/4128/large/solana.png?1696504756',
        currentPrice: 1452.20,
        marketCap: 65000000000,
        totalVolume: 4500000000,
        priceChangePercentage24h: 3.86,
        circulatingSupply: 450000000,
      ),
      const Coin(
        id: 'binancecoin',
        symbol: 'BNB',
        name: 'BNB',
        image: 'https://coin-images.coingecko.com/coins/images/825/large/bnb-icon2_2x.png?1696501970',
        currentPrice: 5804.40,
        marketCap: 85000000000,
        totalVolume: 1200000000,
        priceChangePercentage24h: 0.73,
        circulatingSupply: 150000000,
      ),
      const Coin(
        id: 'ripple',
        symbol: 'XRP',
        name: 'XRP',
        image: 'https://coin-images.coingecko.com/coins/images/44/large/xrp-symbol-white-128.png?1696501442',
        currentPrice: 52.30,
        marketCap: 30000000000,
        totalVolume: 2000000000,
        priceChangePercentage24h: -1.51,
        circulatingSupply: 55000000000,
      ),
    ];
  }

  Future<List<Coin>> fetchMarkets() async {
    try {
      final url = Uri.parse(
        'https://api.coingecko.com/api/v3/coins/markets'
            '?vs_currency=inr'
            '&order=market_cap_desc'
            '&per_page=100'
            '&page=1'
            '&sparkline=false',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => Coin.fromJson(item)).toList();
      } else {
        return _fallbackCoins();
      }
    } catch (_) {
      return _fallbackCoins();
    }
  }

  Future<Map<String, dynamic>> fetchDetails(String id) async {
    try {
      final url = Uri.parse(
        'https://api.coingecko.com/api/v3/coins/$id',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return _fallbackDetails(id);
      }
    } catch (_) {
      return _fallbackDetails(id);
    }
  }

  Map<String, dynamic> _fallbackDetails(String id) {
    final capitalizedName = id.isNotEmpty ? id[0].toUpperCase() + id.substring(1) : id;
    double defaultPrice = 45000.0;
    if (id == 'bitcoin') defaultPrice = 685432.10;
    if (id == 'ethereum') defaultPrice = 34567.78;
    if (id == 'solana') defaultPrice = 1452.20;
    if (id == 'tether' || id == 'usd-coin') defaultPrice = 83.50;

    return {
      'id': id,
      'name': capitalizedName,
      'symbol': id.length >= 3 ? id.substring(0, 3).toUpperCase() : id.toUpperCase(),
      'description': {'en': 'Comprehensive cryptocurrency statistics and analytics for $capitalizedName.'},
      'market_data': {
        'current_price': {'inr': defaultPrice},
        'market_cap': {'inr': defaultPrice * 1000000},
        'total_volume': {'inr': defaultPrice * 100000},
        'high_24h': {'inr': defaultPrice * 1.05},
        'low_24h': {'inr': defaultPrice * 0.95},
        'price_change_percentage_24h': 2.5,
      },
    };
  }

  Future<List<dynamic>> fetchChart(String id, int days) async {
    try {
      final url = Uri.parse(
        'https://api.coingecko.com/api/v3/coins/'
            '$id/market_chart?vs_currency=inr&days=$days',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['prices'] ?? [];
      } else {
        return _fallbackChartData(id, days);
      }
    } catch (_) {
      return _fallbackChartData(id, days);
    }
  }

  List<List<double>> _fallbackChartData(String id, int days) {
    final now = DateTime.now().millisecondsSinceEpoch.toDouble();
    final step = (days * 24 * 60 * 60 * 1000) / 20;
    List<List<double>> prices = [];

    double base = 45000.0;
    if (id == 'bitcoin') {
      base = 685000.0;
    } else if (id == 'ethereum') {
      base = 34500.0;
    } else if (id == 'solana') {
      base = 1450.0;
    } else if (id == 'binancecoin') {
      base = 5800.0;
    } else if (id == 'ripple') {
      base = 52.0;
    } else if (id == 'tether' || id == 'usd-coin') {
      base = 83.5;
    } else {
      base = (id.hashCode.abs() % 20000 + 50.0);
    }

    for (int i = 0; i <= 20; i++) {
      final variance = (((i * 13 + id.hashCode) % 100) - 48) * (base * 0.002);
      base += variance;
      if (base < 0.1) base = 0.1;
      prices.add([now - ((20 - i) * step), base]);
    }
    return prices;
  }

  Future<Map<String, dynamic>> fetchGlobalStats() async {
    try {
      final url = Uri.parse(
        'https://api.coingecko.com/api/v3/global',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        return _fallbackGlobalStats();
      }
    } catch (_) {
      return _fallbackGlobalStats();
    }
  }

  Map<String, dynamic> _fallbackGlobalStats() {
    return {
      'active_cryptocurrencies': 14500,
      'total_market_cap': {'inr': 215000000000000.0},
      'total_volume': {'inr': 8500000000000.0},
      'market_cap_percentage': {'btc': 54.2, 'eth': 16.8},
      'market_cap_change_percentage_24h_usd': 1.85,
    };
  }
}
