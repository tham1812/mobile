import 'package:flutter/material.dart';
import 'package:flutter_application/controllers/auth_controller.dart';
import 'package:flutter_application/controllers/cart_controller.dart';
import 'package:flutter_application/controllers/popular_product_controller.dart';
import 'package:flutter_application/controllers/recommended_product_controller.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:flutter_application/widgets/expandable_text_widget.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class RecommendedFoodDetail extends StatelessWidget {
  final int pageId;
  final String page;

  const RecommendedFoodDetail({
    Key? key,
    required this.pageId,
    required this.page,
  }) : super(key: key);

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
    var product =
        Get.find<RecommendedProductController>().recommendedProductList[pageId];
    Get.find<PopularProductController>().initProduct(
      product,
      Get.find<CartController>(),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [

          SliverAppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: 70,
            title: Row(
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
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFF1F2937),
                      size: 18,
                    ),
                  ),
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
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.shopping_cart_outlined,
                              color: Color(0xFF1F2937),
                              size: 20,
                            ),
                          ),
                          if (controller.totalItems >= 1) ...[
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: AppColors.mainColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    controller.totalItems.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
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
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(24),
              child: Container(
                width: double.maxFinite,
                padding: const EdgeInsets.only(
                  top: 8,
                  bottom: 12,
                  left: 20,
                  right: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Dimensions.radius20(context)),
                    topRight: Radius.circular(Dimensions.radius20(context)),
                  ),
                ),
                child: Text(
                  product.name!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Dimensions.font26(context),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
            pinned: true,
            backgroundColor: AppColors.mainColor,
            expandedHeight: 300,
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                AppConstants.BASE_URL + product.img!,
                width: double.maxFinite,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFFFF7ED),
                  child: Icon(
                    Icons.fastfood_rounded,
                    color: AppColors.mainColor,
                    size: 60,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              margin: EdgeInsets.symmetric(
                horizontal: Dimensions.width20(context),
                vertical: Dimensions.height10(context),
              ),
              child: ExpandableTextWidget(text: product.description!),
            ),
          ),
        ],
      ),

      bottomNavigationBar: GetBuilder<PopularProductController>(
        builder: (controller) {
          final isLoggedIn = Get.find<AuthController>().userLoggedIn();
          final fmt = NumberFormat('#,###', 'vi_VN');

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.width20(context) * 2,
                  vertical: Dimensions.height10(context),
                ),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () =>
                          _requireLogin(() => controller.setQuantity(false)),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isLoggedIn
                              ? AppColors.mainColor
                              : const Color(0xFFE5E7EB),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.remove_rounded,
                          color: isLoggedIn
                              ? Colors.white
                              : const Color(0xFF9CA3AF),
                          size: 20,
                        ),
                      ),
                    ),

                    Column(
                      children: [
                        Text(
                          '${fmt.format((product.price ?? 0).toInt())}₫ × ${controller.inCartItems}',
                          style: TextStyle(
                            fontSize: Dimensions.font20(context),
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                        Text(
                          '= ${fmt.format(((product.price ?? 0) * controller.inCartItems).toInt())}₫',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mainColor,
                          ),
                        ),
                      ],
                    ),

                    GestureDetector(
                      onTap: () =>
                          _requireLogin(() => controller.setQuantity(true)),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isLoggedIn
                              ? AppColors.mainColor
                              : const Color(0xFFE5E7EB),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          color: isLoggedIn
                              ? Colors.white
                              : const Color(0xFF9CA3AF),
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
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
                    Container(
                      padding: EdgeInsets.all(Dimensions.height20(context)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          Dimensions.radius20(context),
                        ),
                      ),
                      child: Icon(
                        Icons.favorite_border_rounded,
                        color: AppColors.mainColor,
                      ),
                    ),

                    GestureDetector(
                      onTap: () =>
                          _requireLogin(() => controller.addItem(product)),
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
                            if (!isLoggedIn) ...[
                              const Icon(
                                Icons.lock_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                            ],
                            BigText(
                              text: isLoggedIn
                                  ? '${fmt.format(product.price)}₫ | Thêm vào giỏ'
                                  : 'Đăng nhập để thêm',
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
