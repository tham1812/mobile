import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_application/base/custom_button.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:get/get.dart';

class OrderSuccessPage extends StatelessWidget {
  final String orderID;
  final int status;
  const OrderSuccessPage({
    required this.orderID,
    required this.status,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (status == 0) {
      Future.delayed(Duration(seconds: 1), () {
        //Get.offNamed(RouteHelper.getInitial());
      });
    }
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: Dimensions.screenWidth(context),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(status == 1 ? Icons.check_circle_outline : Icons.warning_amber_outlined, color: status == 1 ? Colors.green : Colors.red, size: 100),
              SizedBox(height: Dimensions.height45(context)),
              Text(
                status == 1 ? 'Đặt hàng thành công!' : 'Đặt hàng thất bại!',
                style: TextStyle(fontSize: Dimensions.font26(context)),
              ),
              SizedBox(height: Dimensions.height20(context)),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.width20(context),
                  vertical: Dimensions.height10(context),
                ),
              ),
              SizedBox(height: Dimensions.height10(context)),

              Padding(
                padding: EdgeInsets.all(Dimensions.height10(context)),
                child: CustomButton(
                  buttonText: 'Trở về trang chủ',
                  onPressed: () {
                    Get.offNamed(RouteHelper.getInitial());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
