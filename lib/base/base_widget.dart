import 'package:flutter/material.dart';
import 'package:get/get.dart';


class BaseWidget extends StatelessWidget {
  final Widget child;
  final Color? bgColor;
  final bool isEnableScroll;
  final bool useIntrinsicHeightBottomNavigationBar;
  final bool canPop,isAppBarRequired;
  final Widget? bottomAppBar;
  final Widget? appBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Function()? onBackPressManuallyTrigger;

  const BaseWidget({
    super.key,
    required this.child,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bgColor,
    this.isEnableScroll = false,
    this.bottomAppBar,
    this.useIntrinsicHeightBottomNavigationBar = false,
    this.canPop = true,
    this.appBar,
    this.onBackPressManuallyTrigger,
    this.isAppBarRequired = false
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!canPop && onBackPressManuallyTrigger != null) {
          onBackPressManuallyTrigger!();
        }
      },
      child: Scaffold(
        appBar: isAppBarRequired == true
            ? AppBar(
          scrolledUnderElevation: 0,
          backgroundColor: bgColor ?? Theme.of(context).colorScheme.surface,
          centerTitle: true,
          leading: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: IconButton(
              onPressed: () {
                Get.back();
              },
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          //title: //SvgPicture.asset(AppImages.icCalifyLogo),
        )
            : (appBar == null
            ? null
            : (appBar is PreferredSizeWidget
            ? appBar as PreferredSizeWidget
            : PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: appBar!,
        ))),
        backgroundColor: bgColor ?? Theme.of(context).colorScheme.surface,
        floatingActionButton: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: floatingActionButton,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        //floatingActionButtonLocation: floatingActionButtonLocation,
        body: isEnableScroll==false?SafeArea(
          child: child,
        ):SafeArea(
          child: SingleChildScrollView(child: child,),
        ),
        bottomNavigationBar: useIntrinsicHeightBottomNavigationBar
            ? IntrinsicHeight(child: bottomAppBar)
            : bottomAppBar,
      ),
    );
  }
}

