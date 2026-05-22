import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/base/custom_loader.dart';
import 'package:flutter_application/base/show_custom_snackbar.dart';
import 'package:flutter_application/controllers/auth_controller.dart';
import 'package:flutter_application/models/sigup_body_model.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/app_icon.dart';
import 'package:flutter_application/widgets/app_text_field.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:get/get.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    var emailController = TextEditingController();
    var passwordController = TextEditingController();
    var nameController = TextEditingController();
    var phoneController = TextEditingController();

    void _registration(AuthController authController) {
      String email = emailController.text.trim();
      String password = passwordController.text.trim();
      String name = nameController.text.trim();
      String phone = phoneController.text.trim();

      if (name.isEmpty) {
        showCustomSnackBar("Nhập tên của bạn", title: "Tên");
      } else if (phone.isEmpty) {
        showCustomSnackBar("Nhập số điện thoại", title: "Số điện thoại");
      } else if (email.isEmpty) {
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
        //showCustomSnackBar("Đăng ký thành công", title: "Thành công");
        SignUpBody signUpBody = SignUpBody(
          email: email,
          password: password,
          name: name,
          phone: phone,
        );
        authController.resgistration(signUpBody).then((status) {
          if (status.isSuccess) {
            print("success registration");
            Get.offNamed(RouteHelper.getSignInPage());
          } else {
            showCustomSnackBar(status.message);
          }
        });
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          GetBuilder<AuthController>(
            builder: (_authController) {
              return !_authController.isLoading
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
                          AppTextField(
                            textController: nameController,
                            hintText: "Tên",
                            icon: Icons.person,
                          ),
                          SizedBox(height: Dimensions.height20(context)),
                          AppTextField(
                            textController: phoneController,
                            hintText: "Số điện thoại",
                            icon: Icons.phone,
                          ),
                          SizedBox(height: Dimensions.height20(context)),
                          //signup button
                          GestureDetector(
                            onTap: () {
                              _registration(_authController);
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
                                  text: "Đăng ký",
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
                              text: "Bạn đã có tài khoản? ",
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: Dimensions.font16(context),
                              ),
                              children: [
                                TextSpan(
                                  text: "Đăng nhập",
                                  style: TextStyle(
                                    color: AppColors.mainColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: Dimensions.font16(context),
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Get.back();
                                    },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: Dimensions.screenHeight(context) * 0.05,
                          ),
                        ],
                      ),
                    )
                  : const CustomLoader();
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
