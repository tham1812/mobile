import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/controllers/popular_product_controller.dart';
import 'package:flutter_application/controllers/recommended_product_controller.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenStateState();
}

class _SplashScreenStateState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late Animation<double> animation;
  late AnimationController controller;

  Future<void> _loadResource() async {
    await Get.find<PopularProductController>().getPopularProductList();
    await Get.find<RecommendedProductController>().getRecommendedProductList();
  }

  @override
  void initState() {
    super.initState();
    _loadResource().then((value) {
      Timer(Duration(seconds: 3), () => Get.offNamed(RouteHelper.getInitial()));
    });
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();
    animation = CurvedAnimation(parent: controller, curve: Curves.linear);

    Timer(Duration(seconds: 3), () => Get.offNamed(RouteHelper.getInitial()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: animation,
            child: Image.asset(
              "assets/image/logo.png",
              width: Dimensions.splashImg(context),
            ),
          ),
          Center(
            child: Image.asset(
              "assets/image/logo2.png",
              width: Dimensions.splashImg(context),
            ),
          ),
        ],
      ),
    );
  }
}
