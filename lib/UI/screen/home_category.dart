import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/animator_container.dart';
import '../controller/coin_controller.dart';
import '../model/coin_model.dart';
import 'coin_details.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final CoinController controller = Get.find<CoinController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Crypto Market',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: controller.fetchCoins,
              tooltip: 'Refresh Markets',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search field with modern container
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (value) {
                controller.searchText.value = value;
              },
              decoration: InputDecoration(
                hintText: 'Search coins by name or symbol...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
                filled: true,
                fillColor: Colors.white.withOpacity(0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
                ),
              ),
            ),
          ),

          // Filter Chips & Sort Controls Bar (Same height & aligned)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  // Filter Chips
                  Expanded(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _filterChip('All', 'all'),
                        const SizedBox(width: 8),
                        _filterChip('Gainers 🚀', 'gainers'),
                        const SizedBox(width: 8),
                        _filterChip('Losers 🔻', 'losers'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Sort Dropdown Button Container (Matched height: 44)
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Obx(() => DropdownButton<String>(
                          value: controller.sortBy.value,
                          dropdownColor: const Color(0xFF1E293B),
                          underline: const SizedBox(),
                          icon: const Icon(Icons.sort, size: 18, color: Colors.blueAccent),
                          style: const TextStyle(fontSize: 13, color: Colors.white),
                          items: const [
                            DropdownMenuItem(value: 'market_cap', child: Text('Market Cap')),
                            DropdownMenuItem(value: 'price', child: Text('Price')),
                            DropdownMenuItem(value: 'change_24h', child: Text('24h Change')),
                            DropdownMenuItem(value: 'name', child: Text('Name')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              controller.sortBy.value = value;
                            }
                          },
                        )),
                        const SizedBox(width: 4),
                        Obx(() => IconButton(
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            controller.ascending.value
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            size: 18,
                            color: Colors.blueAccent,
                          ),
                          onPressed: () {
                            controller.ascending.toggle();
                          },
                          tooltip: 'Toggle Sort Direction',
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Coin list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (controller.errorMessage.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        controller.errorMessage.value,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: controller.fetchCoins,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              final List<Coin> coinList = controller.filteredCoins;

              if (coinList.isEmpty) {
                return const Center(
                  child: Text(
                    'No matching coins found',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchCoins,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: coinList.length,
                  itemBuilder: (context, index) {
                    final coin = coinList[index];
                    final isPositive = coin.priceChangePercentage24h >= 0;

                    return AnimatorContainer(
                      duration: const Duration(milliseconds: 500),
                      delay: Duration(milliseconds: (index * 40).clamp(0, 400)),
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
                                    radius: 24,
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
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          coin.symbol.toUpperCase(),
                                          style: TextStyle(
                                            color: Colors.grey.shade400,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${coin.currentPrice.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (isPositive ? Colors.green : Colors.red)
                                              .withOpacity(0.15),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          '${isPositive ? '+' : ''}${coin.priceChangePercentage24h.toStringAsFixed(2)}%',
                                          style: TextStyle(
                                            color: isPositive
                                                ? Colors.greenAccent
                                                : Colors.redAccent,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    onPressed: () {
                                      controller.toggleWatchlist(coin.id);
                                    },
                                    icon: Obx(() {
                                      final isAdded =
                                          controller.watchlistIds.contains(coin.id);
                                      return Icon(
                                        isAdded
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: isAdded
                                            ? Colors.redAccent
                                            : Colors.grey,
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    return Obx(() {
      final isSelected = controller.filterType.value == value;
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(
            label: Text(label),
            selected: isSelected,
            visualDensity: VisualDensity.compact,
            selectedColor: Colors.blueAccent.withOpacity(0.3),
            backgroundColor: Colors.white.withOpacity(0.05),
            labelStyle: TextStyle(
              color: isSelected ? Colors.cyanAccent : Colors.grey.shade300,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            onSelected: (selected) {
              if (selected) {
                controller.filterType.value = value;
              }
            },
          ),
        ),
      );
    });
  }
}
