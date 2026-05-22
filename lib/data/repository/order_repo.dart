import 'package:flutter_application/data/api/api_client.dart';
import 'package:flutter_application/models/place_order_model.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:get/get.dart';

class OrderRepo {
  final ApiClient apiClient;
  OrderRepo({required this.apiClient});

  Future<Response> placeOrder(PlaceOrderModel placeOrder)async{
    return await apiClient.postData(AppConstants.PLACE_ORDER_URI, placeOrder.toJson());
  }

  Future<Response> getOrderList()async{
    return await apiClient.getData(AppConstants.ORDER_LIST_URI);
  }

  Future<Response> updateOrderStatus(int orderId, String status) async {
    final uri = '/api/v1/customer/orders/$orderId/status';
    return await apiClient.postData(uri, {'order_status': status});
  }
}