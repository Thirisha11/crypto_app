import 'package:get/get.dart';
import '../UI/controller/coin_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CoinController>(() => CoinController());
  }
}
