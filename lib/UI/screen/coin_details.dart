// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../controller/coin_controller.dart';
// import '../model/coin_model.dart';
//
//
// class CoinDetailsScreen extends StatelessWidget {
//   final Coin coin;
//   const CoinDetailsScreen({super.key, required this.coin});
//
//   String money(num value) => '\$${value.toStringAsFixed(2)}';
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<CoinController>().repository;
//     // final controller = Get.put(
//     //   CoinDetailsController(repository, coin.id),
//     //   tag: coin.id,
//     // );
//
//     return Scaffold(
//       appBar: AppBar(title: Text('${coin.name} Details')),
//       body: Obx(() {
//         if (controller.isLoading.value &&
//             controller.details.isEmpty) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         if (controller.errorMessage.value.isNotEmpty &&
//             controller.details.isEmpty) {
//           return Center(child: Text(controller.errorMessage.value));
//         }
//
//         final market = controller.details['market_data']
//         as Map<String, dynamic>? ?? {};
//         final price = market['current_price'] as Map<String, dynamic>? ?? {};
//         final marketCap = market['market_cap'] as Map<String, dynamic>? ?? {};
//         final volume = market['total_volume'] as Map<String, dynamic>? ?? {};
//         final supply = market['circulating_supply'] as num? ?? 0;
//         final usdPrice = (price['usd'] as num?)?.toDouble() ?? coin.currentPrice;
//
//         return ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             Center(
//               child: Column(
//                 children: [
//                   if (coin.image.isNotEmpty)
//                     Image.network(coin.image, width: 56, height: 56),
//                   const SizedBox(height: 8),
//                   Text(coin.name,
//                       style: Theme.of(context).textTheme.headlineSmall),
//                   Text(coin.symbol),
//                   const SizedBox(height: 8),
//                   Text(money(usdPrice),
//                       style: Theme.of(context).textTheme.headlineMedium),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             const Text('Market statistics',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 10),
//             _StatTile('Market cap', money((marketCap['usd'] as num?) ?? 0)),
//             _StatTile('24h volume', money((volume['usd'] as num?) ?? 0)),
//             _StatTile('Circulating supply', supply.toStringAsFixed(2)),
//             _StatTile('24h change',
//                 '${coin.priceChangePercentage24h.toStringAsFixed(2)}%'),
//             const SizedBox(height: 20),
//             Row(
//               children: [
//                 const Expanded(
//                   child: Text('Price history',
//                       style:
//                       TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 ),
//                 for (final days in [1, 7, 30])
//                   Padding(
//                     padding: const EdgeInsets.only(left: 5),
//                     child: Obx(() => ChoiceChip(
//                       label: Text('${days}D'),
//                       selected: controller.selectedDays.value == days,
//                       onSelected: (_) => controller.loadChart(days),
//                     )),
//                   ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             SizedBox(
//               height: 220,
//               child: Obx(() {
//                 if (controller.prices.length < 2) {
//                   return const Center(child: Text('Chart data unavailable'));
//                 }
//                 final spots = controller.prices
//                     .asMap()
//                     .entries
//                     .map((entry) =>
//                     FlSpot(entry.key.toDouble(), entry.value))
//                     .toList();
//                 return LineChart(
//                   LineChartData(
//                     gridData: const FlGridData(show: true),
//                     titlesData: const FlTitlesData(
//                       topTitles:
//                       AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                       rightTitles:
//                       AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                       bottomTitles:
//                       AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                     ),
//                     borderData: FlBorderData(show: false),
//                     lineBarsData: [
//                       LineChartBarData(
//                         spots: spots,
//                         isCurved: true,
//                         dotData: const FlDotData(show: false),
//                         belowBarData: BarAreaData(show: true),
//                       ),
//                     ],
//                   ),
//                 );
//               }),
//             ),
//           ],
//         );
//       }),
//     );
//   }
// }
//
// class _StatTile extends StatelessWidget {
//   final String label;
//   final String value;
//   const _StatTile(this.label, this.value);
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       child: ListTile(
//         title: Text(label),
//         trailing: Text(value,
//             style: const TextStyle(fontWeight: FontWeight.bold)),
//       ),
//     );
//   }
// }
//

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/coin_controller.dart';

class CoinDetailScreen extends StatefulWidget {

  final String coinId;

  const CoinDetailScreen({
    super.key,
    required this.coinId,
  });

  @override
  State<CoinDetailScreen> createState() =>
      _CoinDetailScreenState();
}

class _CoinDetailScreenState
    extends State<CoinDetailScreen> {

  late CoinController controller;

  @override
  void initState() {
    super.initState();

    controller = Get.find<CoinController>();

    controller.loadDetails(widget.coinId);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text('Coin Details'),
      ),

      body: Obx(() {

        if (controller.isDetailLoading.value) {

          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.detailError.isNotEmpty) {

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                Text(controller.detailError.value),

                ElevatedButton(
                  onPressed: () {
                    controller.loadDetails(widget.coinId);
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final coin = controller.details;

        if (coin.isEmpty) {
          return const Center(
            child: Text('No details available'),
          );
        }

        final marketData =
            coin['market_data'] ?? {};

        final image =
            coin['image']?['large'] ?? '';

        final currentPrice =
            marketData['current_price']?['inr'] ?? 0;

        final change =
            marketData['price_change_percentage_24h'] ?? 0;

        final marketCap =
            marketData['market_cap']?['inr'] ?? 0;

        final high =
            marketData['high_24h']?['inr'] ?? 0;

        final low =
            marketData['low_24h']?['inr'] ?? 0;

        final supply =
            marketData['circulating_supply'] ?? 0;

        final totalSupply =
            marketData['total_supply'] ?? 0;

        return SingleChildScrollView(

          padding: const EdgeInsets.all(16),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              // Coin image and name

              Row(

                children: [

                  Image.network(
                    image,
                    width: 55,
                    height: 55,
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.currency_bitcoin, size: 45),
                  ),

                  const SizedBox(width: 15),

                  Expanded(

                    child: Column(

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Text(
                          coin['name'] ?? '',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          (coin['symbol'] ?? '')
                              .toString()
                              .toUpperCase(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Current price

              const Text(
                'Current Price',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '₹${currentPrice.toString()}',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '${change >= 0 ? '+' : ''}${(change as num).toStringAsFixed(2)}%',
                style: TextStyle(
                  fontSize: 17,
                  color: change >= 0
                      ? Colors.green
                      : Colors.red,
                ),
              ),

              const SizedBox(height: 25),

              const Divider(),

              // Chart section

              const Text(
                'Price Chart',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Row(

                mainAxisAlignment:
                MainAxisAlignment.spaceEvenly,

                children: [

                  _chartButton(1, '1D'),

                  _chartButton(7, '7D'),

                  _chartButton(30, '30D'),

                ],
              ),

              const SizedBox(height: 20),

              Obx(() {

                final chartPrices = controller.prices;

                if (chartPrices.isEmpty) {
                  return const SizedBox(
                    height: 180,
                    child: Center(
                      child: Text('Chart data unavailable'),
                    ),
                  );
                }

                final maxPrice =
                chartPrices.reduce((a, b) =>
                a > b ? a : b);

                final minPrice =
                chartPrices.reduce((a, b) =>
                a < b ? a : b);

                return SizedBox(
                  height: 180,

                  child: CustomPaint(
                    size: Size.infinite,

                    painter: PriceChartPainter(
                      prices: chartPrices.toList(),
                      minPrice: minPrice,
                      maxPrice: maxPrice,
                    ),
                  ),
                );
              }),

              const SizedBox(height: 25),

              // Market information

              const Text(
                'Market Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              _infoRow(
                'Market Cap',
                '₹${marketCap.toString()}',
              ),

              _infoRow(
                '24H High',
                '₹${high.toString()}',
              ),

              _infoRow(
                '24H Low',
                '₹${low.toString()}',
              ),

              _infoRow(
                'Circulating Supply',
                supply.toString(),
              ),

              _infoRow(
                'Total Supply',
                totalSupply?.toString() ?? 'N/A',
              ),

            ],
          ),
        );
      }),
    );
  }

  Widget _chartButton(int days, String label) {

    return Obx(() {

      final selected =
          controller.selectedDays.value == days;

      return ElevatedButton(

        style: ElevatedButton.styleFrom(
          backgroundColor:
          selected ? Colors.blue : Colors.grey.shade200,
          foregroundColor:
          selected ? Colors.white : Colors.black,
        ),

        onPressed: () {
          controller.loadChart(widget.coinId, days);
        },

        child: Text(label),
      );
    });
  }

  Widget _infoRow(String title, String value) {

    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 12),

      child: Row(

        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,

        children: [

          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Chart painter

class PriceChartPainter extends CustomPainter {

  final List<double> prices;
  final double minPrice;
  final double maxPrice;

  PriceChartPainter({
    required this.prices,
    required this.minPrice,
    required this.maxPrice,
  });

  @override
  void paint(Canvas canvas, Size size) {

    if (prices.length < 2) return;

    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final path = Path();

    final difference = maxPrice - minPrice;

    for (int i = 0; i < prices.length; i++) {

      final x = i * size.width / (prices.length - 1);

      final y = difference == 0
          ? size.height / 2
          : size.height -
          ((prices[i] - minPrice) /
              difference * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant PriceChartPainter oldDelegate) {
    return oldDelegate.prices != prices;
  }
}
