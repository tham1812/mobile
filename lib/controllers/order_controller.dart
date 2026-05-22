import 'package:flutter_application/data/repository/order_repo.dart';
import 'package:flutter_application/models/order_model.dart';
import 'package:flutter_application/models/place_order_model.dart';
import 'package:get/get.dart';

class OrderController extends GetxController implements GetxService {
  OrderRepo orderRepo;
  OrderController({required this.orderRepo});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<OrderModel> _currentOrdersList = [];
  List<OrderModel> get currentOrdersList => _currentOrdersList;

  List<OrderModel> _historyOrdersList = [];
  List<OrderModel> get historyOrdersList => _historyOrdersList;

  Future<void> placeOrder(
    PlaceOrderModel placeOrder,
    Function(bool, String, String) callBack,
  ) async {
    _isLoading = true;
    Response response = await orderRepo.placeOrder(placeOrder);
    if (response.statusCode == 200) {
      _isLoading = false;
      String message = response.body['message'];
      String orderId = response.body['order_id'].toString();
      callBack(true, message, orderId);
    } else {
      callBack(false, response.statusText!, '-1');
    }
  }

  Future<void> getOrderList() async {
    _isLoading = true;
    update();
    try {
      Response response = await orderRepo.getOrderList();
      if (response.statusCode == 200) {
        _historyOrdersList = [];
        _currentOrdersList = [];

        var body = response.body;
        List orderItems = [];
        if (body is List) {
          orderItems = body;
        } else if (body is Map && body['orders'] is List) {
          orderItems = body['orders'];
        }

        for (var order in orderItems) {
          OrderModel orderModel = OrderModel.fromJson(order);

          const currentStatuses = {
            'pending', 
            'preparing', 
            'delivering', 
            // 'processing',
            // 'accepted',
            // 'handover',
            // 'picked_up',
          };

          if (currentStatuses.contains(orderModel.orderStatus)) {
            _currentOrdersList.add(orderModel);
          } else {
            _historyOrdersList.add(orderModel);
          }
        }
      } else {
        _historyOrdersList = [];
        _currentOrdersList = [];
      }
    } catch (e) {
      _historyOrdersList = [];
      _currentOrdersList = [];
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      Response response = await orderRepo.updateOrderStatus(orderId, status);
      if (response.statusCode == 200) {
        // update local lists
        _currentOrdersList = _currentOrdersList.map((o) {
          if (o.id == orderId) {
            o.orderStatus = status;
          }
          return o;
        }).toList();
        _historyOrdersList = _historyOrdersList.map((o) {
          if (o.id == orderId) {
            o.orderStatus = status;
          }
          return o;
        }).toList();
        update();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
