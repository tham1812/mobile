import 'package:flutter_application/controllers/cart_controller.dart';
import 'package:flutter_application/controllers/location_controller.dart';
import 'package:flutter_application/data/repository/auth_repo.dart';
import 'package:flutter_application/models/response_model.dart';
import 'package:flutter_application/models/sigup_body_model.dart';
import 'package:get/get.dart';

class AuthController extends GetxController implements GetxService {
  final AuthRepo authRepo;
  AuthController({required this.authRepo});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<ResponseModel> resgistration(SignUpBody signUpBody) async {
    _isLoading = true;
    update();
    Response response = await authRepo.registration(signUpBody);
    late ResponseModel responseModel;
    if (response.statusCode == 200) {
      await authRepo.saveUserToken(response.body["token"]);
      authRepo.saveUserEmail(signUpBody.email ?? '');
      responseModel = ResponseModel(true, response.body["token"]);
    } else {
      responseModel = ResponseModel(false, response.statusText!);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  Future<ResponseModel> login(String email, String password) async {
    _isLoading = true;
    update();
    Response response = await authRepo.login(email, password);
    late ResponseModel responseModel;
    if (response.statusCode == 200) {
      final token = response.body["token"];
      await authRepo.saveUserToken(token);

      // So sánh email với tài khoản đang lưu cart
      final savedEmail = authRepo.getSavedEmail();
      final isSameUser = savedEmail.isNotEmpty && savedEmail == email;

      authRepo.saveUserEmail(email);

      final cartController = Get.find<CartController>();
      if (isSameUser) {
        cartController.getCartData();
      } else {
        cartController.clear();
        cartController.removeCartSharedPreferences();
      }

      await Get.find<LocationController>().getAddressList();

      responseModel = ResponseModel(true, token);
    } else {
      responseModel = ResponseModel(false, response.statusText!);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  void saveUserNumberAndPassword(String number, String password) {
    authRepo.saveUserNumberAndPassword(number, password);
  }

  bool userLoggedIn() {
    return authRepo.userLoggedIn();
  }

  bool clearSharedData() {
    return authRepo.clearSharedData();
  }
}