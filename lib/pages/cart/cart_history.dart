import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application/base/no_data_page.dart';
import 'package:flutter_application/controllers/cart_controller.dart';
import 'package:flutter_application/models/cart_model.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/app_icon.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:flutter_application/widgets/small_text.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CartHistory extends StatelessWidget {
  const CartHistory({super.key});

  @override
  Widget build(BuildContext context) {
    var getCartHistoryList = Get.find<CartController>()
        .getCartHistoryList()
        .reversed
        .toList();
    Map<String, int> cartItemsPerOrder = Map();

    for (int i = 0; i < getCartHistoryList.length; i++) {
      if (cartItemsPerOrder.containsKey(getCartHistoryList[i].time)) {
        cartItemsPerOrder.update(
          getCartHistoryList[i].time!,
          (value) => ++value,
        );
      } else {
        cartItemsPerOrder.putIfAbsent(getCartHistoryList[i].time!, () => 1);
      }
    }

    List<int> cartItemsPerOrderToList() {
      return cartItemsPerOrder.entries.map((e) => e.value).toList();
    }

    List<String> cartOrderTimeToList() {
      return cartItemsPerOrder.entries.map((e) => e.key).toList();
    }

    List<int> itemsPerOrder = cartItemsPerOrderToList();
    var listCounter = 0;
    Widget timewidget(int index) {
      var outputDate = DateTime.now().toString();
      if (index < getCartHistoryList.length) {
        DateTime parseDate = DateFormat(
          "yyyy-MM-dd HH:mm:ss",
        ).parse(getCartHistoryList[listCounter].time!);
        var inputDate = DateTime.parse(parseDate.toString());
        var outputFormat = DateFormat("MM/dd/yyyy hh:mm a");
        var outputDate = outputFormat.format(inputDate);
      }
      return BigText(text: outputDate);
    }

    return Scaffold(
      body: Column(
        children: [
          Container(
            height: Dimensions.height10(context) * 9,
            color: AppColors.mainColor,
            width: double.maxFinite,
            padding: EdgeInsets.only(
              top: Dimensions.height20(context),
              left: Dimensions.width20(context),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                BigText(text: "Cart History", color: Colors.white),
                // AppIcon(
                //   icon: Icons.shopping_cart_outlined,
                //   iconColor: AppColors.mainColor,
                //   backgroundColor: AppColors.buttonBackgroundColor,
                // ),
              ],
            ),
          ),
          GetBuilder<CartController>(
            builder: (_cartController) {
              return _cartController.getCartHistoryList().length > 0
                  ? Expanded(
                      child: Container(
                        margin: EdgeInsets.only(
                          top: Dimensions.height20(context),
                          left: Dimensions.width20(context),
                          right: Dimensions.width20(context),
                        ),
                        child: MediaQuery.removePadding(
                          removeTop: true,
                          context: context,
                          child: ListView(
                            children: [
                              for (int i = 0; i < itemsPerOrder.length; i++)
                                Container(
                                  margin: EdgeInsets.only(
                                    bottom: Dimensions.height20(context),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: Dimensions.height10(context),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      timewidget(listCounter),
                                      SizedBox(
                                        height: Dimensions.height10(context),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Wrap(
                                            direction: Axis.horizontal,
                                            children: List.generate(itemsPerOrder[i], (
                                              index,
                                            ) {
                                              if (listCounter <
                                                  getCartHistoryList.length) {
                                                listCounter++;
                                              }
                                              return index <= 2
                                                  ? Container(
                                                      height:
                                                          Dimensions.height20(
                                                            context,
                                                          ) *
                                                          4,
                                                      width:
                                                          Dimensions.height20(
                                                            context,
                                                          ) *
                                                          4,
                                                      margin: EdgeInsets.only(
                                                        right:
                                                            Dimensions.width10(
                                                              context,
                                                            ) /
                                                            2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              Dimensions.radius20(
                                                                context,
                                                              ),
                                                            ),
                                                        image: DecorationImage(
                                                          fit: BoxFit.cover,
                                                          image: NetworkImage(
                                                            AppConstants
                                                                    .BASE_URL +
                                                                getCartHistoryList[listCounter -
                                                                        1]
                                                                    .img!,
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                  : Container();
                                            }),
                                          ),
                                          Container(
                                            height:
                                                Dimensions.height20(context) *
                                                4,
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                SmallText(
                                                  text: "Total",
                                                  color: AppColors.titleColor,
                                                ),
                                                BigText(
                                                  text:
                                                      itemsPerOrder[i]
                                                          .toString() +
                                                      " Items",
                                                  color: AppColors.titleColor,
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
                        ),
                      ),
                    )
                  : SizedBox(
                      height: MediaQuery.of(context).size.height / 1.5,
                      child: const Center(
                        child: NoDataPage(
                          text: "Giỏ hàng trống!",
                          imgPath: "assets/image/empty_cart.png",
                        ),
                      ),
                    );
            },
          ),
        ],
      ),
    );
  }
}
