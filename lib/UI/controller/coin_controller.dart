import 'package:get/get.dart';

import '../model/coin_model.dart';
import '../repository/coin_repository.dart';

class CoinController extends GetxController {
  final CoinRepository coinRepo = CoinRepository();

  RxList<Coin> coins = <Coin>[].obs;

  RxBool isLoading = false.obs;

  RxString errorMessage = ''.obs;

  RxString searchText = ''.obs;

  // Sorting and Filtering
  RxString sortBy = 'market_cap'.obs; // 'market_cap', 'price', 'change_24h', 'name'
  RxBool ascending = false.obs;
  RxString filterType = 'all'.obs; // 'all', 'gainers', 'losers'

  RxList<String> watchlistIds = <String>[].obs;
  RxInt currentSelectedIndex = 0.obs;

  // Selected coin details
  final RxMap<String, dynamic> details = <String, dynamic>{}.obs;
  final RxList<double> prices = <double>[].obs;
  final RxBool isDetailLoading = false.obs;
  final RxString detailError = ''.obs;
  final RxInt selectedDays = 7.obs;

  // Market stats
  final RxMap<String, dynamic> globalStats = <String, dynamic>{}.obs;
  final RxBool isLoadingStats = false.obs;
  final RxString statsError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCoins();
  }

  // Fetch coin list
  Future<void> fetchCoins() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await coinRepo.fetchMarkets();
      coins.assignAll(response);
    } catch (e) {
      errorMessage.value = 'Unable to load coins';
    } finally {
      isLoading.value = false;
    }
  }

  // Filtered and sorted coins for Home Screen
  List<Coin> get filteredCoins {
    var result = coins.toList();

    // 1. Search query filter
    final query = searchText.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((coin) {
        return coin.name.toLowerCase().contains(query) ||
            coin.symbol.toLowerCase().contains(query);
      }).toList();
    }

    // 2. Category filter
    if (filterType.value == 'gainers') {
      result = result.where((coin) => coin.priceChangePercentage24h >= 0).toList();
    } else if (filterType.value == 'losers') {
      result = result.where((coin) => coin.priceChangePercentage24h < 0).toList();
    }

    // 3. Sorting
    result.sort((a, b) {
      int comparison = 0;
      if (sortBy.value == 'price') {
        comparison = a.currentPrice.compareTo(b.currentPrice);
      } else if (sortBy.value == 'change_24h') {
        comparison = a.priceChangePercentage24h.compareTo(b.priceChangePercentage24h);
      } else if (sortBy.value == 'name') {
        comparison = a.name.compareTo(b.name);
      } else {
        // default market_cap
        comparison = a.marketCap.compareTo(b.marketCap);
      }
      return ascending.value ? comparison : -comparison;
    });

    return result;
  }

  // Add or remove watchlist
  void toggleWatchlist(String coinId) {
    if (watchlistIds.contains(coinId)) {
      watchlistIds.remove(coinId);
    } else {
      watchlistIds.add(coinId);
    }
  }

  // Get watchlist coins
  List<Coin> get watchlistCoins {
    return coins.where((coin) {
      return watchlistIds.contains(coin.id);
    }).toList();
  }

  Future<void> loadDetails(String coinId) async {
    try {
      isDetailLoading.value = true;
      detailError.value = '';

      final response = await coinRepo.fetchDetails(coinId);
      details.assignAll(response);

      await loadChart(coinId, selectedDays.value);
    } catch (e) {
      detailError.value = 'Unable to load coin details';
    } finally {
      isDetailLoading.value = false;
    }
  }

  // Fetch coin chart
  Future<void> loadChart(String coinId, int days) async {
    try {
      selectedDays.value = days;
      final response = await coinRepo.fetchChart(coinId, days);

      prices.assignAll(
        response.map((item) {
          return (item[1] as num).toDouble();
        }).toList(),
      );
    } catch (e) {
      prices.clear();
    }
  }

  // Fetch global market statistics
  Future<void> loadGlobalStats() async {
    try {
      isLoadingStats.value = true;
      statsError.value = '';

      final response = await coinRepo.fetchGlobalStats();
      globalStats.assignAll(response);
    } catch (e) {
      statsError.value = 'Unable to load market statistics';
    } finally {
      isLoadingStats.value = false;
    }
  }
}
