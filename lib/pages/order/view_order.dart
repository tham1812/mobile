import 'package:flutter/material.dart';
import 'package:flutter_application/controllers/order_controller.dart';
import 'package:flutter_application/models/order_model.dart';
import 'package:flutter_application/pages/order/order_detail_page.dart';
import 'package:flutter_application/pages/order/tracking_page.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ViewOrder extends StatelessWidget {
  final bool isCurrent;
  const ViewOrder({Key? key, required this.isCurrent}) : super(key: key);

  // ── Status helpers ────────────────────────────────────────────────────────
  Color _statusColor(String? s) {
    switch (s) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'preparing':
        return const Color(0xFF3B82F6);
      case 'delivering':
        return const Color(0xFFA855F7);
      case 'delivered':
        return const Color(0xFF22C55E);
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF9CA3AF);
    }
  }

  String _statusLabel(String? s) {
    switch (s) {
      case 'pending':
        return 'Chờ xử lý';
      case 'preparing':
        return 'Đang nấu';
      case 'delivering':
        return 'Đang giao';
      case 'delivered':
        return 'Đã giao';
      case 'cancelled':
        return 'Đã huỷ';
      default:
        return s ?? '';
    }
  }

  IconData _statusIcon(String? s) {
    switch (s) {
      case 'pending':
        return Icons.schedule_rounded;
      case 'preparing':
        return Icons.outdoor_grill_rounded;
      case 'delivering':
        return Icons.delivery_dining_rounded;
      case 'delivered':
        return Icons.check_circle_rounded;
      case 'cancelled':
        return Icons.cancel_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'vi_VN');

    return GetBuilder<OrderController>(
      builder: (orderController) {
        // Loading
        if (orderController.isLoading) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.mainColor),
          );
        }

        final List<OrderModel> orderList = isCurrent
            ? orderController.currentOrdersList.reversed.toList()
            : orderController.historyOrdersList.reversed.toList();

        // Empty state
        if (orderList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.mainColor.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCurrent
                        ? Icons.pending_actions_rounded
                        : Icons.receipt_long_rounded,
                    size: 38,
                    color: AppColors.mainColor.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isCurrent
                      ? 'Không có đơn đang xử lý'
                      : 'Chưa có đơn hoàn thành',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isCurrent
                      ? 'Đơn hàng mới sẽ hiện ở đây'
                      : 'Lịch sử đơn hàng sẽ hiện ở đây',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.fromLTRB(
            Dimensions.width20(context),
            Dimensions.height10(context),
            Dimensions.width20(context),
            Dimensions.height20(context),
          ),
          itemCount: orderList.length,
          itemBuilder: (context, index) {
            final order = orderList[index];
            final statusColor = _statusColor(order.orderStatus);
            final isDelivering = order.orderStatus == 'delivering';

            return Container(
              margin: EdgeInsets.only(bottom: Dimensions.height10(context) + 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ─────────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.06),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _statusIcon(order.orderStatus),
                            color: statusColor,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Đơn #${order.id}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              if (order.createdAt != null)
                                Text(
                                  order.createdAt!.length > 16
                                      ? order.createdAt!.substring(0, 16)
                                      : order.createdAt!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _statusLabel(order.orderStatus),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Order info ──────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 14,
                              color: const Color(0xFF9CA3AF),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${order.detailsCount ?? order.cart?.length ?? 0} món',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${fmt.format(order.orderAmount ?? 0)}₫',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.mainColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Divider ─────────────────────────────────────────────
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Divider(height: 1, color: Color(0xFFF3F4F6)),
                  ),

                  // ── Action buttons ──────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Row(
                      children: [
                        // Nút Chi tiết
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Get.to(
                              () => OrderDetailPage(order: order),
                              transition: Transition.rightToLeft,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.receipt_long_rounded,
                                    size: 15,
                                    color: Color(0xFF6B7280),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Chi tiết',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Nút Theo dõi (chỉ hiện khi đang giao)
                        if (isDelivering) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Get.to(
                                () => TrackingPage(order: order),
                                transition: Transition.downToUp,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.mainColor,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.mainColor.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(
                                      Icons.delivery_dining_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Theo dõi',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
