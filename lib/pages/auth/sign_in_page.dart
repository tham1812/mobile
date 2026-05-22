import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/base/custom_loader.dart';
import 'package:flutter_application/base/show_custom_snackbar.dart';
import 'package:flutter_application/controllers/auth_controller.dart';
import 'package:flutter_application/pages/auth/sign_up_page.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/app_icon.dart';
import 'package:flutter_application/widgets/app_text_field.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:get/get.dart';
import 'package:flutter_application/controllers/user_controller.dart';

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    var emailController = TextEditingController();
    var passwordController = TextEditingController();

    void _login(AuthController authController) async {
      String email = emailController.text.trim();
      String password = passwordController.text.trim();

      if (email.isEmpty) {
        showCustomSnackBar("Nhập email", title: "Email");
      } else if (!GetUtils.isEmail(email)) {
        showCustomSnackBar("Nhập email hợp lệ", title: "Địa chỉ email hợp lệ");
      } else if (password.isEmpty) {
        showCustomSnackBar("Nhập mật khẩu", title: "Mật khẩu");
      } else if (password.length < 6) {
        showCustomSnackBar(
          "Mật khẩu phải có ít nhất 6 ký tự",
          title: "Mật khẩu",
        );
      } else {
        final status = await authController.login(email, password);
        if (status.isSuccess) {
          // Lấy thông tin user rồi điều hướng về trang chính
          await Get.find<UserController>().getUserInfo();
          Get.offAllNamed(RouteHelper.getInitial());

          final user = Get.find<UserController>().userModel;
          
          
        } else {
          showCustomSnackBar(status.message);
        }
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          GetBuilder<AuthController>(
            builder: (authController) {
              return !authController.isLoading
                  ? SingleChildScrollView(
                      physics: BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          SizedBox(
                            height: Dimensions.screenHeight(context) * 0.05,
                          ),
                          Container(
                            height: Dimensions.screenHeight(context) * 0.25,
                            child: Center(
                              child: CircleAvatar(
                                backgroundColor: Colors.white,
                                radius: 80,
                                backgroundImage: AssetImage(
                                  "assets/image/logo.png",
                                ),
                              ),
                            ),
                          ),
                          Container(
                            margin: EdgeInsets.only(
                              left: Dimensions.width20(context),
                            ),
                            //width: double.maxFinite,
                            child: Column(
                              //crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Xin chào",
                                  style: TextStyle(
                                    fontSize:
                                        Dimensions.font20(context) * 3 +
                                        Dimensions.font20(context) / 2,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: Dimensions.height20(context)),
                          AppTextField(
                            textController: emailController,
                            hintText: "Email",
                            icon: Icons.email,
                          ),
                          SizedBox(height: Dimensions.height20(context)),
                          AppTextField(
                            textController: passwordController,
                            hintText: "Mật khẩu",
                            icon: Icons.password_sharp,
                            isObscure: true,
                          ),
                          SizedBox(height: Dimensions.height20(context)),

                          Row(
                            children: [
                              Expanded(child: Container()),
                              RichText(
                                text: TextSpan(
                                  text: "Đăng nhập vào tài khoản của bạn",
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: Dimensions.font16(context),
                                  ),
                                ),
                              ),
                              SizedBox(width: Dimensions.width20(context)),
                            ],
                          ),
                          SizedBox(
                            height: Dimensions.screenHeight(context) * 0.05,
                          ),
                          //signin button
                          GestureDetector(
                            onTap: () {
                              _login(authController);
                            },
                            child: Container(
                              width: Dimensions.screenWidth(context) / 2,
                              height: Dimensions.screenHeight(context) / 13,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  Dimensions.radius30(context),
                                ),
                                color: AppColors.mainColor,
                              ),
                              child: Center(
                                child: BigText(
                                  text: "Đăng nhập",
                                  color: Colors.white,
                                  size:
                                      Dimensions.font20(context) +
                                      Dimensions.font20(context) / 2,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: Dimensions.height15(context)),
                          RichText(
                            text: TextSpan(
                              text: "Bạn chưa có tài khoản? ",
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: Dimensions.font16(context),
                              ),
                              children: [
                                TextSpan(
                                  text: "Đăng ký",
                                  style: TextStyle(
                                    color: AppColors.mainColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: Dimensions.font16(context),
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Get.to(
                                        () => SignUpPage(),
                                        transition: Transition.fade,
                                      );
                                    },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : CustomLoader();
            },
          ),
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
        ],
      ),
    );
  }
}




// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_application/base/custom_loader.dart';
// import 'package:flutter_application/base/show_custom_snackbar.dart';
// import 'package:flutter_application/controllers/auth_controller.dart';
// import 'package:flutter_application/controllers/user_controller.dart';
// import 'package:flutter_application/pages/auth/sign_up_page.dart';
// import 'package:flutter_application/routes/route_helper.dart';
// import 'package:flutter_application/utils/colors.dart';
// import 'package:flutter_application/utils/dimensions.dart';
// import 'package:flutter_application/widgets/app_icon.dart';
// import 'package:flutter_application/widgets/app_text_field.dart';
// import 'package:flutter_application/widgets/big_text.dart';
// import 'package:get/get.dart';

// class SignInPage extends StatelessWidget {
//   const SignInPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     var emailController = TextEditingController();
//     var passwordController = TextEditingController();

//     void _login(AuthController authController) async {
//       String email = emailController.text.trim();
//       String password = passwordController.text.trim();

//       if (email.isEmpty) {
//         showCustomSnackBar("Nhập email", title: "Email");
//         return;
//       } else if (!GetUtils.isEmail(email)) {
//         showCustomSnackBar("Nhập email hợp lệ", title: "Địa chỉ email hợp lệ");
//         return;
//       } else if (password.isEmpty) {
//         showCustomSnackBar("Nhập mật khẩu", title: "Mật khẩu");
//         return;
//       } else if (password.length < 6) {
//         showCustomSnackBar(
//           "Mật khẩu phải có ít nhất 6 ký tự",
//           title: "Mật khẩu",
//         );
//         return;
//       }

//       final status = await authController.login(email, password);
//       if (status.isSuccess) {
//         // Lấy thông tin user rồi điều hướng về trang chính
//         await Get.find<UserController>().getUserInfo();
//         Get.offAllNamed(RouteHelper.getInitial());

//         final user = Get.find<UserController>().userModel;
//         Get.snackbar(
//           'Chào mừng',
//           'Chào mừng ${user?.name ?? ''}',
//           snackPosition: SnackPosition.TOP,
//           backgroundColor: AppColors.mainColor,
//           colorText: Colors.white,
//         );
//       } else {
//         showCustomSnackBar(status.message);
//       }
//     }