import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/animator_container.dart';
import '../controller/coin_controller.dart';
import 'coin_details.dart';

class MarketStatisticsScreen extends StatefulWidget {
  const MarketStatisticsScreen({super.key});

  @override
  State<MarketStatisticsScreen> createState() =>
      _MarketStatisticsScreenState();
}

class _MarketStatisticsScreenState
    extends State<MarketStatisticsScreen> {
  late CoinController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CoinController>();
    controller.loadGlobalStats();

    if (controller.coins.isEmpty) {
      controller.fetchCoins();
    }
  }

  String formatNumber(dynamic value) {
    if (value == null) return 'N/A';
    final number = (value as num).toDouble();

    if (number >= 1000000000000) {
      return '₹${(number / 1000000000000).toStringAsFixed(2)} T';
    }
    if (number >= 1000000000) {
      return '₹${(number / 1000000000).toStringAsFixed(2)} B';
    }
    if (number >= 1000000) {
      return '₹${(number / 1000000).toStringAsFixed(2)} M';
    }
    return '₹${number.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Market Statistics',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: controller.loadGlobalStats,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Stats',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingStats.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.statsError.isNotEmpty) {
          return Center(
            child: AnimatorContainer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    controller.statsError.value,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: controller.loadGlobalStats,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final stats = controller.globalStats;

        if (stats.isEmpty) {
          return const Center(
            child: Text('No statistics available'),
          );
        }

        final marketCap = stats['total_market_cap']?['inr'];
        final volume = stats['total_volume']?['inr'];
        final btc = stats['market_cap_percentage']?['btc'];
        final eth = stats['market_cap_percentage']?['eth'];
        final activeCoins = stats['active_cryptocurrencies'] ?? 0;
        final marketChange =
            stats['market_cap_change_percentage_24h_usd'] ?? 0;

        return RefreshIndicator(
          onRefresh: controller.loadGlobalStats,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Overview Section
              AnimatorContainer(
                child: Text(
                  'Global Market Overview',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              AnimatorContainer(
                delay: const Duration(milliseconds: 50),
                child: _statCard(
                  title: 'Total Market Cap',
                  value: formatNumber(marketCap),
                  icon: Icons.public,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(height: 12),

              AnimatorContainer(
                delay: const Duration(milliseconds: 100),
                child: _statCard(
                  title: '24H Trading Volume',
                  value: formatNumber(volume),
                  icon: Icons.bar_chart_rounded,
                  color: Colors.orangeAccent,
                ),
              ),
              const SizedBox(height: 12),

              AnimatorContainer(
                delay: const Duration(milliseconds: 150),
                child: _statCard(
                  title: 'Active Cryptocurrencies',
                  value: activeCoins.toString(),
                  icon: Icons.currency_bitcoin_rounded,
                  color: Colors.purpleAccent,
                ),
              ),
              const SizedBox(height: 12),

              AnimatorContainer(
                delay: const Duration(milliseconds: 200),
                child: _statCard(
                  title: 'Market Cap Change (24H)',
                  value: '${(marketChange as num).toStringAsFixed(2)}%',
                  icon: Icons.trending_up_rounded,
                  color: marketChange >= 0 ? Colors.greenAccent : Colors.redAccent,
                ),
              ),
              const SizedBox(height: 28),

              // Dominance Section
              AnimatorContainer(
                delay: const Duration(milliseconds: 250),
                child: Text(
                  'Market Dominance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              AnimatorContainer(
                delay: const Duration(milliseconds: 300),
                child: _dominanceCard('Bitcoin Dominance', btc, Colors.orangeAccent),
              ),
              const SizedBox(height: 12),

              AnimatorContainer(
                delay: const Duration(milliseconds: 350),
                child: _dominanceCard('Ethereum Dominance', eth, Colors.blueAccent),
              ),
              const SizedBox(height: 28),

              // Top Coins Section
              AnimatorContainer(
                delay: const Duration(milliseconds: 400),
                child: Text(
                  'Top 5 Cryptocurrencies',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (controller.coins.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Loading top coins...'),
                  ),
                )
              else
                ...controller.coins.take(5).toList().asMap().entries.map((entry) {
                  final index = entry.key;
                  final coin = entry.value;

                  return AnimatorContainer(
                    delay: Duration(milliseconds: 450 + (index * 50)),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Get.to(
                              () => CoinDetailScreen(coinId: coin.id),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: Colors.white10,
                                  backgroundImage: NetworkImage(coin.image),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        coin.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        coin.symbol.toUpperCase(),
                                        style: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '₹${coin.currentPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      }),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dominanceCard(
    String title,
    dynamic value,
    Color color,
  ) {
    final percentage = (value as num?)?.toDouble() ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(2)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (percentage / 100).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.1),
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
