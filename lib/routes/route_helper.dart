import 'package:flutter_application/pages/address/add_address_page.dart';
import 'package:flutter_application/pages/address/pick_address_map.dart';
import 'package:flutter_application/pages/auth/sign_in_page.dart';
import 'package:flutter_application/pages/cart/cart_page.dart';
import 'package:flutter_application/pages/food/popular_food_detail.dart';
import 'package:flutter_application/pages/food/recommended_food_detail.dart';
import 'package:flutter_application/pages/home/home_page.dart';
import 'package:flutter_application/pages/order/order_confirm_page.dart';
import 'package:flutter_application/pages/payment/order_success_page.dart';
import 'package:flutter_application/pages/splash/splash_page.dart';
import 'package:get/get.dart';

class RouteHelper {
  static const String splashPage = '/splash-page';
  static const String initial = '/';
  static const String popularFood = '/popular-food';
  static const String recommendedFood = '/recommended-food';
  static const String cartPage = '/cart-page';
  static const String signIn = '/sign-in';

  static const String addAddress = '/add-address';
  static const String pickAddressMap = '/pick-address';
  static const String orderSuccess = '/order-successful';

  static const String orderConfirmPage = '/order-confirm';

  static String getSplashPage() => '$splashPage';
  static String getInitial() => '$initial';

  static String getPopularFood(int pageId, String page) =>
      '$popularFood?pageId=$pageId&page=$page';

  static String getRecommendedFood(int pageId, String page) =>
      '$recommendedFood?pageId=$pageId&page=$page';

  static String getCartPage() => '$cartPage';
  static String getSignInPage() => '$signIn';
  static String getAddAddressPage() => '$addAddress';
  static String getPickAddressPage() => '$pickAddressMap';
  static String getOrderSuccessPage(String orderID, String status) =>
      '$orderSuccess?id=$orderID&status=$status';
  static String getOrderConfirmPage() => '$orderConfirmPage';

  static List<GetPage> routes = [
    GetPage(
      name: pickAddressMap,
      page: () {
        PickAddressMap _pickAddress = Get.arguments;
        return _pickAddress;
      },
    ),
    GetPage(name: splashPage, page: () => SplashScreen()),
    GetPage(
      name: initial,
      page: () {
        return HomePage();
      },
      transition: Transition.fade,
    ),
    GetPage(
      name: signIn,
      page: () {
        return SignInPage();
      },
      transition: Transition.fade,
    ),

    GetPage(
      name: popularFood,
      page: () {
        var pageId = Get.parameters['pageId'];
        var page = Get.parameters['page'];

        return PopularFoodDetail(pageId: int.parse(pageId!), page: page!);
      },
      transition: Transition.fadeIn,
    ),

    GetPage(
      name: recommendedFood,
      page: () {
        var pageId = Get.parameters['pageId'];
        var page = Get.parameters['page'];

        return RecommendedFoodDetail(pageId: int.parse(pageId!), page: page!);
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: cartPage,
      page: () {
        return CartPage();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: addAddress,
      page: () {
        return AddAddressPage();
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: orderSuccess,
      page: () {
        return OrderSuccessPage(
          orderID: Get.parameters['id']!,
          status: Get.parameters['status'].toString().contains("success")
              ? 1
              : 0,
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: orderConfirmPage,
      page: () => const OrderConfirmPage(),
      transition: Transition.rightToLeft,
    ),
  ];
}
