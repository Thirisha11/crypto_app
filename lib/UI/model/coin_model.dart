class Coin {
  final String id;
  final String name;
  final String symbol;
  final String image;
  final double currentPrice;
  final double marketCap;
  final double totalVolume;
  final double priceChangePercentage24h;
  final double circulatingSupply;

  const Coin({
    required this.id,
    required this.name,
    required this.symbol,
    required this.image,
    required this.currentPrice,
    required this.marketCap,
    required this.totalVolume,
    required this.priceChangePercentage24h,
    required this.circulatingSupply,
  });

  factory Coin.fromJson(Map<String, dynamic> json) {
    double numberValue(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    return Coin(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown',
      symbol: (json['symbol']?.toString() ?? '').toUpperCase(),
      image: json['image']?.toString() ?? '',
      currentPrice: numberValue(json['current_price']),
      marketCap: numberValue(json['market_cap']),
      totalVolume: numberValue(json['total_volume']),
      priceChangePercentage24h:
      numberValue(json['price_change_percentage_24h']),
      circulatingSupply: numberValue(json['circulating_supply']),
    );
  }
}

