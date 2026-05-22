import 'package:flutter/material.dart';
import 'package:flutter_application/base/no_data_page.dart';
import 'package:flutter_application/base/show_custom_snackbar.dart';
import 'package:flutter_application/controllers/auth_controller.dart';
import 'package:flutter_application/controllers/cart_controller.dart';
import 'package:flutter_application/controllers/location_controller.dart';
import 'package:flutter_application/controllers/order_controller.dart';
import 'package:flutter_application/controllers/popular_product_controller.dart';
import 'package:flutter_application/controllers/recommended_product_controller.dart';
import 'package:flutter_application/controllers/user_controller.dart';
import 'package:flutter_application/models/place_order_model.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/app_icon.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CartPage extends StatelessWidget {
  const CartPage({Key? key}) : super(key: key);

  void _requireLogin(VoidCallback action) {
    if (Get.find<AuthController>().userLoggedIn()) {
      action();
    } else {
      Get.toNamed(RouteHelper.getSignInPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'vi_VN');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Stack(
        children: [
          Positioned(
            top: Dimensions.height20(context) * 3,
            left: Dimensions.width20(context),
            right: Dimensions.width20(context),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: AppIcon(
                    icon: Icons.arrow_back_ios,
                    iconColor: Colors.white,
                    backgroundColor: AppColors.mainColor,
                    iconSize: Dimensions.iconSize24(context),
                  ),
                ),
                Text(
                  'Giỏ hàng',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.toNamed(RouteHelper.getInitial()),
                  child: AppIcon(
                    icon: Icons.home_outlined,
                    iconColor: Colors.white,
                    backgroundColor: AppColors.mainColor,
                    iconSize: Dimensions.iconSize24(context),
                  ),
                ),
              ],
            ),
          ),

          // ── Cart list ────────────────────────────────────────────────────
          GetBuilder<CartController>(
            builder: (_cartController) {
              return _cartController.getItems.isNotEmpty
                  ? Positioned(
                      top: Dimensions.height20(context) * 5,
                      left: Dimensions.width20(context),
                      right: Dimensions.width20(context),
                      bottom: 0,
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: GetBuilder<CartController>(
                          builder: (cartController) {
                            final cartList = cartController.getItems;
                            return ListView.builder(
                              itemCount: cartList.length,
                              itemBuilder: (_, index) {
                                final item = cartList[index];
                                final itemTotal =
                                    (item.price ?? 0) * (item.quantity ?? 1);

                                return Container(
                                  margin: EdgeInsets.only(
                                    bottom: Dimensions.height10(context),
                                    top: index == 0
                                        ? Dimensions.height15(context)
                                        : 0,
                                  ),
                                  padding: EdgeInsets.all(
                                    Dimensions.height10(context),
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(
                                      Dimensions.radius20(context),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      // Image
                                      GestureDetector(
                                        onTap: () {
                                          var popularIndex =
                                              Get.find<
                                                    PopularProductController
                                                  >()
                                                  .popularProductList
                                                  .indexOf(item.product!);
                                          if (popularIndex >= 0) {
                                            Get.toNamed(
                                              RouteHelper.getPopularFood(
                                                popularIndex,
                                                "cartpage",
                                              ),
                                            );
                                          } else {
                                            var recommendedIndex =
                                                Get.find<
                                                      RecommendedProductController
                                                    >()
                                                    .recommendedProductList
                                                    .indexOf(item.product!);
                                            Get.toNamed(
                                              RouteHelper.getRecommendedFood(
                                                recommendedIndex,
                                                "cartpage",
                                              ),
                                            );
                                          }
                                        },
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            Dimensions.radius20(context),
                                          ),
                                          child: Image.network(
                                            AppConstants.BASE_URL +
                                                (item.img ?? ''),
                                            width:
                                                Dimensions.height20(context) *
                                                4,
                                            height:
                                                Dimensions.height20(context) *
                                                4,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                                  width:
                                                      Dimensions.height20(
                                                        context,
                                                      ) *
                                                      4,
                                                  height:
                                                      Dimensions.height20(
                                                        context,
                                                      ) *
                                                      4,
                                                  color: const Color(
                                                    0xFFFFF7ED,
                                                  ),
                                                  child: Icon(
                                                    Icons.fastfood_rounded,
                                                    color: AppColors.mainColor,
                                                    size: 28,
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),

                                      SizedBox(
                                        width: Dimensions.width10(context),
                                      ),

                                      // Info + controls
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Name
                                            Text(
                                              item.name ?? '',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF1F2937),
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),

                                            SizedBox(
                                              height:
                                                  Dimensions.height10(context) /
                                                  2,
                                            ),

                                            Text(
                                              '${fmt.format(item.price ?? 0)}₫ / phần',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF9CA3AF),
                                              ),
                                            ),

                                            SizedBox(
                                              height:
                                                  Dimensions.height10(context) /
                                                  2,
                                            ),

                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  '${fmt.format(itemTotal)}₫',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.mainColor,
                                                  ),
                                                ),

                                                // Quantity controls
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal:
                                                        Dimensions.width10(
                                                          context,
                                                        ),
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFF3F4F6,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () => _requireLogin(
                                                          () => cartController
                                                              .addItem(
                                                                item.product!,
                                                                -1,
                                                              ),
                                                        ),
                                                        child: Icon(
                                                          Icons.remove_rounded,
                                                          color: AppColors
                                                              .signColor,
                                                          size: 18,
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal:
                                                                  Dimensions.width10(
                                                                    context,
                                                                  ) /
                                                                  2,
                                                            ),
                                                        child: Text(
                                                          item.quantity
                                                              .toString(),
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: Color(
                                                                  0xFF1F2937,
                                                                ),
                                                              ),
                                                        ),
                                                      ),
                                                      GestureDetector(
                                                        onTap: () => _requireLogin(
                                                          () => cartController
                                                              .addItem(
                                                                item.product!,
                                                                1,
                                                              ),
                                                        ),
                                                        child: Icon(
                                                          Icons.add_rounded,
                                                          color: AppColors
                                                              .signColor,
                                                          size: 18,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    )
                  : Center(
                      child: NoDataPage(
                        text: "Không có sản phẩm nào trong giỏ hàng",
                      ),
                    );
            },
          ),
        ],
      ),

      // ── Bottom checkout bar ──────────────────────────────────────────────
      bottomNavigationBar: GetBuilder<CartController>(
        builder: (cartController) {
          return Container(
            height: Dimensions.bottomHeighBar(context),
            padding: EdgeInsets.symmetric(
              vertical: Dimensions.height20(context),
              horizontal: Dimensions.width20(context),
            ),
            decoration: BoxDecoration(
              color: AppColors.buttonBackgroundColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Dimensions.radius20(context) * 2),
                topRight: Radius.circular(Dimensions.radius20(context) * 2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Total amount
                Container(
                  padding: EdgeInsets.symmetric(
                    vertical: Dimensions.height10(context),
                    horizontal: Dimensions.width20(context),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      Dimensions.radius20(context),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tổng cộng',
                        style: TextStyle(
                          fontSize: 11,
                          color: const Color(0xFF9CA3AF),
                        ),
                      ),
                      BigText(
                        text: '${fmt.format(cartController.totalAmount)}₫',
                      ),
                    ],
                  ),
                ),

                // Checkout button
                GestureDetector(
                  onTap: () {
                    if (Get.find<AuthController>().userLoggedIn()) {
                      if (Get.find<LocationController>().addressList.isEmpty) {
                        Get.toNamed(RouteHelper.getAddAddressPage());
                      } else {
                        Get.toNamed(RouteHelper.getOrderConfirmPage());
                        return;
                        var location = Get.find<LocationController>()
                            .getUserAddress();
                        var cart = Get.find<CartController>().getItems;
                        var user = Get.find<UserController>().userModel;
                        PlaceOrderModel placeOrder = PlaceOrderModel(
                          cart: cart,
                          orderAmount: cartController.totalAmount.toDouble(),
                          orderNote: "",
                          distance: 10.0,
                          latitude: location.latitude,
                          longitude: location.longitude,
                          address: location.address,
                          contactPersonName: user?.name ?? "",
                          contactPersonNumber: user?.phone ?? "",
                        );
                        Get.find<OrderController>().placeOrder(
                          placeOrder,
                          _callBack,
                        );
                      }
                    } else {
                      Get.toNamed(RouteHelper.getSignInPage());
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: Dimensions.height20(context),
                      horizontal: Dimensions.width20(context),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mainColor,
                      borderRadius: BorderRadius.circular(
                        Dimensions.radius20(context),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.mainColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.payment_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        BigText(text: "Thanh toán", color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _callBack(bool isSuccess, String message, String orderId) {
    if (isSuccess) {
      Get.find<CartController>().clear();
      Get.find<CartController>().removeCartSharedPreferences();
      Get.find<CartController>().addToHistory();
      Get.offNamed(RouteHelper.getOrderSuccessPage(orderId, "success"));
    } else {
      showCustomSnackBar(message);
    }
  }
}
