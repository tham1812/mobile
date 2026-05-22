import 'package:flutter/material.dart';
import 'package:flutter_application/controllers/auth_controller.dart';
import 'package:flutter_application/controllers/cart_controller.dart';
import 'package:flutter_application/controllers/popular_product_controller.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/app_column.dart';
import 'package:flutter_application/widgets/app_icon.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:flutter_application/widgets/expandable_text_widget.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class PopularFoodDetail extends StatelessWidget {
  final int pageId;
  final String page;

  const PopularFoodDetail({Key? key, required this.pageId, required this.page})
      : super(key: key);

  void _requireLogin(VoidCallback action) {
    if (Get.find<AuthController>().userLoggedIn()) {
      action();
    } else {
      Get.toNamed(RouteHelper.getSignInPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    var product =
        Get.find<PopularProductController>().popularProductList[pageId];
    Get.find<PopularProductController>().initProduct(
      product,
      Get.find<CartController>(),
    );

    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Positioned(
            left: 0,
            right: 0,
            child: Container(
              width: double.maxFinite,
              height: Dimensions.PopularFoodImgSize(context),
              decoration: BoxDecoration(
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: NetworkImage(AppConstants.BASE_URL + product.img!),
                ),
              ),
            ),
          ),

          // Icon widgets
          Positioned(
            top: Dimensions.height45(context),
            left: Dimensions.width20(context),
            right: Dimensions.width45(context),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    if (page == "cartpage") {
                      Get.toNamed(RouteHelper.getCartPage());
                    } else {
                      Get.toNamed(RouteHelper.getInitial());
                    }
                  },
                  child: AppIcon(icon: Icons.arrow_back_ios),
                ),
                GetBuilder<PopularProductController>(
                  builder: (controller) {
                    return GestureDetector(
                      onTap: () {
                        if (controller.totalItems >= 1) {
                          Get.toNamed(RouteHelper.getCartPage());
                        }
                      },
                      child: Stack(
                        children: [
                          AppIcon(icon: Icons.shopping_cart_outlined),
                          if (controller.totalItems >= 1) ...[
                            Positioned(
                              right: 0,
                              top: 0,
                              child: AppIcon(
                                icon: Icons.circle,
                                size: 20,
                                iconColor: Colors.transparent,
                                backgroundColor: AppColors.mainColor,
                              ),
                            ),
                            Positioned(
                              right: 7,
                              top: 2,
                              child: BigText(
                                text: controller.totalItems.toString(),
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Food info
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            top: Dimensions.PopularFoodImgSize(context) - 20,
            child: Container(
              padding: EdgeInsets.only(
                left: Dimensions.width20(context),
                right: Dimensions.width20(context),
                top: Dimensions.height20(context),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(Dimensions.radius20(context)),
                  topLeft: Radius.circular(Dimensions.radius20(context)),
                ),
              ),
              child: Container(
                padding: EdgeInsets.only(
                  top: Dimensions.height20(context),
                  left: 15,
                  right: 15,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppColumn(text: product.name!),
                    SizedBox(height: Dimensions.height20(context)),
                    BigText(text: "Giới thiệu"),
                    SizedBox(height: Dimensions.height20(context)),
                    Expanded(
                      child: SingleChildScrollView(
                        child:
                            ExpandableTextWidget(text: product.description!),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: GetBuilder<PopularProductController>(
        builder: (popularProduct) {
          final isLoggedIn = Get.find<AuthController>().userLoggedIn();

          return Container(
            height: Dimensions.bottomHeighBar(context),
            padding: EdgeInsets.only(
              top: Dimensions.height20(context),
              bottom: Dimensions.height20(context),
              left: Dimensions.width20(context),
              right: Dimensions.width20(context),
            ),
            decoration: BoxDecoration(
              color: AppColors.buttonBackgroundColor,
              borderRadius: BorderRadius.only(
                topLeft:
                    Radius.circular(Dimensions.radius20(context) * 2),
                topRight:
                    Radius.circular(Dimensions.radius20(context) * 2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    vertical: Dimensions.height20(context),
                    horizontal: Dimensions.width20(context),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                        Dimensions.radius20(context)),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _requireLogin(
                            () => popularProduct.setQuantity(false)),
                        child: Icon(Icons.remove,
                            color: AppColors.signColor),
                      ),
                      SizedBox(width: Dimensions.width10(context) / 2),
                      BigText(
                          text: popularProduct.inCartItems.toString()),
                      SizedBox(width: Dimensions.width10(context) / 2),
                      GestureDetector(
                        onTap: () => _requireLogin(
                            () => popularProduct.setQuantity(true)),
                        child: Icon(Icons.add,
                            color: AppColors.signColor),
                      ),
                    ],
                  ),
                ),

                GestureDetector(
                  onTap: () => _requireLogin(
                      () => popularProduct.addItem(product)),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: Dimensions.height20(context),
                      horizontal: Dimensions.width20(context),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mainColor,
                      borderRadius: BorderRadius.circular(
                          Dimensions.radius20(context)),
                    ),
                    child: Row(
                      children: [
                        if (!isLoggedIn) ...[
                          const Icon(Icons.lock_rounded,
                              color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                        ],
                        BigText(
                          text: isLoggedIn
                              ? '${NumberFormat('#,###', 'vi_VN').format(product.price)}₫ | Thêm vào giỏ'
                              : 'Đăng nhập để thêm',
                          color: Colors.white,
                        ),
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
}