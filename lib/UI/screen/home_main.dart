import 'package:crypto_research_application/UI/screen/market_stats.dart';
import 'package:crypto_research_application/UI/screen/watch_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base/base_widget.dart';
import '../controller/coin_controller.dart';
import 'home_category.dart';
class HomeScreenMain extends StatefulWidget {
  final int? bottomBarIndex;

  const HomeScreenMain({super.key, this.bottomBarIndex});

  @override
  State<HomeScreenMain> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreenMain> {
  final CoinController controller = Get.find<CoinController>();
  int previousPositionIndex = 0;
  final List<Widget> screens = [
    HomeScreen(),
    MarketStatisticsScreen(),
    WatchlistScreen(),

  ];

  @override
  void initState() {
    if (widget.bottomBarIndex != null) {
      controller.currentSelectedIndex.value = widget.bottomBarIndex ?? 0;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      bgColor: Colors.black,
      bottomAppBar: IntrinsicHeight(
        child: Container(
          padding:EdgeInsets.all(4),
          margin: const EdgeInsets.only(bottom: 15,left: 5,right: 5,top: 5),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),

            boxShadow: [
              BoxShadow(
                  color: Colors.white.withAlpha(28),
                  blurRadius: 4,
                  offset: Offset(0, 0)
              )
            ],
            borderRadius: BorderRadius.circular(40),
          ),
          //padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              customBottomNavigationBar(
                position: 0,
                title: "Coin List",
                icon: Icons.currency_exchange,
              ),

              customBottomNavigationBar(
                position: 1,
                title: "Market Stats",
                icon: Icons.query_stats,
              ),
              customBottomNavigationBar(
                position: 2,
                title: "Watchlist",
                icon: Icons.assessment_outlined,
              ),
            ],
          ),
        ),
      ),
      child: Obx(() => screens[controller.currentSelectedIndex.value]),
    );
  }

  Widget customBottomNavigationBar({
    required int position,
    required String title,
    required IconData icon,
  }) {
    return Expanded(
      child: InkWell(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: () {
          previousPositionIndex = controller.currentSelectedIndex.value;
          controller.currentSelectedIndex.value = position;
        },
        child: Obx(() {
          bool isSelected = position == controller.currentSelectedIndex.value;
          final activeColor = Colors.cyanAccent;
          final inactiveColor = Colors.grey.shade400;

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected ? Colors.blueAccent.withOpacity(0.25) : Colors.transparent,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: isSelected ? activeColor : inactiveColor,
                  size: 22,
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? activeColor : inactiveColor,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class AppSliderAnimation extends StatefulWidget {
  final Widget child;
  final bool fromRight;

  const AppSliderAnimation({
    super.key,
    required this.child,
    this.fromRight = false,
  });

  @override
  State<AppSliderAnimation> createState() => _AppSliderAnimationState();
}

class _AppSliderAnimationState extends State<AppSliderAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _setupAnimation();
    _controller.forward();
  }

  void _setupAnimation() {
    _animation = Tween<Offset>(
      begin: widget.fromRight
          ? const Offset(1.0, 0.0) // slide from right
          : const Offset(-1.0, 0.0), // slide from left
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant AppSliderAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only re-animate if child or direction changes
    // if (oldWidget.child.key != widget.child.key ||
    //     oldWidget.fromRight != widget.fromRight) {
    _controller.reset();
    _setupAnimation();
    _controller.forward();
    // }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("_AppSliderAnimationState12  build");
    return SlideTransition(position: _animation, child: widget.child);
  }
}