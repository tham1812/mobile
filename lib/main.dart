import 'package:flutter/material.dart';
import 'package:flutter_application/controllers/cart_controller.dart';
import 'package:flutter_application/controllers/popular_product_controller.dart';
import 'package:flutter_application/controllers/recommended_product_controller.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:get/get.dart';
import 'helper/dependencies.dart' as dep;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dep.init();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    Get.find<CartController>().getCartData();
    return GetBuilder<PopularProductController>(
      builder: (_) {
        return GetBuilder<RecommendedProductController>(
          builder: (_) {
            return GetMaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Flutter Demo',
              //home: SignInPage(),
              initialRoute: RouteHelper.getSplashPage(),
              getPages: RouteHelper.routes,
              theme: ThemeData(
                primaryColor: AppColors.mainColor,
                fontFamily: 'Lato',
              ),
            );
          },
        );
      },
    );
  }
}
