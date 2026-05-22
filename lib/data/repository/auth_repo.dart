import 'package:flutter_application/data/api/api_client.dart';
import 'package:flutter_application/models/sigup_body_model.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  AuthRepo({required this.apiClient, required this.sharedPreferences});

  static const String _userEmailKey = 'logged_user_email';

  Future<Response> registration(SignUpBody signUpBody) async {
    return await apiClient.postData(
        AppConstants.REGISTRATION_URI, signUpBody.toJson());
  }

  Future<Response> login(String email, String password) async {
    return await apiClient.postData(AppConstants.LOGIN_URI, {
      "email": email,
      "password": password,
    });
  }

  Future<bool> saveUserToken(String token) async {
    apiClient.token = token;
    apiClient.updateHeader(token);
    return await sharedPreferences.setString(AppConstants.TOKEN, token);
  }

  bool userLoggedIn() {
    return sharedPreferences.containsKey(AppConstants.TOKEN) &&
        (sharedPreferences.getString(AppConstants.TOKEN) ?? '').isNotEmpty;
  }

  Future<String> getUserToken() async {
    return sharedPreferences.getString(AppConstants.TOKEN) ?? "None";
  }

  Future<void> saveUserNumberAndPassword(String number, String password) async {
    try {
      await sharedPreferences.setString(AppConstants.PHONE, number);
      await sharedPreferences.setString(AppConstants.PASSWORD, password);
    } catch (e) {
      throw e;
    }
  }

  // ── Email để so sánh tài khoản khi login lại ──────────────────────────────
  void saveUserEmail(String email) {
    sharedPreferences.setString(_userEmailKey, email);
  }

  String getSavedEmail() {
    return sharedPreferences.getString(_userEmailKey) ?? '';
  }

  /// Logout: chỉ xóa token + credentials
  /// GIỮ LẠI cart, cart history, email để restore khi login lại đúng tài khoản
  bool clearSharedData() {
    sharedPreferences.remove(AppConstants.TOKEN);
    sharedPreferences.remove(AppConstants.PHONE);
    sharedPreferences.remove(AppConstants.PASSWORD);
    apiClient.token = "";
    apiClient.updateHeader("");
    // KHÔNG xóa: CART_LIST, CART_HISTORY_LIST, _userEmailKey, USER_ADDRESS
    return true;
  }
}