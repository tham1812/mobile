import 'package:flutter_application/models/address_model.dart';
import 'package:flutter_application/models/cart_model.dart';

class OrderModel {
  late int id;
  late int userId;
  double? orderAmount;
  String? orderStatus;

  String? paymentStatus;
  double? totalTaxAmount;
  String? orderNote;
  String? createdAt;
  String? updatedAt;
  double? deliveryCharge;
  String? scheduledAt;
  String? otp;
  String? pending;
  String? accepted;
  String? confirmed;
  String? processing;
  String? handover;
  String? pickedUp;
  String? delivered;
  String? canceled;
  String? refunded;
  String? refundedRequested;
  String? failed;
  int? scheduled;
  int? detailsCount;

  AddressModel? deliveryAddress;
  List<CartModel>? cart;

  OrderModel({
    required this.id,
    required this.userId,
    this.orderAmount,
    this.orderStatus,
    this.paymentStatus,
    this.totalTaxAmount,
    this.orderNote,
    this.createdAt,
    this.updatedAt,
    this.deliveryCharge,
    this.scheduledAt,
    this.otp,
    this.pending,
    this.accepted,
    this.confirmed,
    this.processing,
    this.handover,
    this.pickedUp,
    this.delivered,
    this.canceled,
    this.refunded,
    this.refundedRequested,
    this.failed,
    this.scheduled,
    this.detailsCount,
    this.deliveryAddress,
  });

  OrderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    orderAmount = json['order_amount']?.toDouble();
    orderStatus = json['order_status'];
    paymentStatus = json['payment_status'] ?? "pending";
    totalTaxAmount = 10000.0;
    orderNote = json['order_note'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deliveryCharge = 10000.0;
    scheduledAt = json['scheduled_at'] ?? "";
    otp = json['otp'];
    pending = json['pending'] ?? "";
    accepted = json['accepted'] ?? "";
    confirmed = json['confirmed'] ?? "";
    processing = json['processing'] ?? "";
    handover = json['handover'] ?? "";
    pickedUp = json['picked_up'] ?? "";
    delivered = json['delivered'] ?? "";
    canceled = json['canceled'] ?? "";
    // refunded = json['refunded'];
    // refundedRequested = json['refunded_requested'];
    failed = json['failed'] ?? "";
    scheduled = json['scheduled'];
    detailsCount = json['details_count'];

    deliveryAddress = (json['delivery_address'] != null
        ? new AddressModel.fromJson(json['delivery_address'])
        : null)!;

    if (json['cart'] != null) {
      cart = <CartModel>[];
      json['cart'].forEach((v) {
        cart!.add(CartModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['order_amount'] = this.orderAmount;
    data['order_status'] = this.orderStatus;
    data['payment_status'] = this.paymentStatus;
    data['total_tax_amount'] = this.totalTaxAmount;
    data['order_note'] = this.orderNote;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['delivery_charge'] = this.deliveryCharge;
    data['scheduled_at'] = this.scheduledAt;
    data['otp'] = this.otp;
    data['pending'] = this.pending;
    data['accepted'] = this.accepted;
    data['confirmed'] = this.confirmed;
    data['processing'] = this.processing;
    data['handover'] = this.handover;
    data['picked_up'] = this.pickedUp;
    data['delivered'] = this.delivered;
    data['canceled'] = this.canceled;
    data['refunded'] = this.refunded;
    data['refunded_requested'] = this.refundedRequested;
    data['failed'] = this.failed;
    data['scheduled'] = this.scheduled;
    data['details_count'] = this.detailsCount;

    if (this.deliveryAddress != null) {
      data['delivery_address'] = this.deliveryAddress?.toJson();
    }
    if (cart != null) {
      data['cart'] = cart!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
