import 'package:flutter/material.dart';
import 'package:flutter_application/models/order_model.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application/pages/order/tracking_page.dart';
import 'package:get/get.dart';

class OrderDetailPage extends StatelessWidget {
  final OrderModel order;

  const OrderDetailPage({Key? key, required this.order}) : super(key: key);

  // ── Helpers ────────────────────────────────────────────────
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
        return Colors.grey;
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

  // Timeline steps
  static const _steps = [
    ('pending', 'Đặt hàng', Icons.receipt_long_rounded),
    ('preparing', 'Đang nấu', Icons.outdoor_grill_rounded),
    ('delivering', 'Đang giao', Icons.delivery_dining_rounded),
    ('delivered', 'Đã giao', Icons.check_circle_rounded),
  ];

  int _stepIndex(String? status) {
    switch (status) {
      case 'pending':
        return 0;
      case 'preparing':
        return 1;
      case 'delivering':
        return 2;
      case 'delivered':
        return 3;
      default:
        return -1; // cancelled
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'vi_VN');
    final statusColor = _statusColor(order.orderStatus);
    final isCancelled = order.orderStatus == 'cancelled';
    final currentStep = _stepIndex(order.orderStatus);
    final totalItems =
        order.cart?.fold<int>(0, (s, e) => s + (e.quantity ?? 1)) ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: CustomScrollView(
        slivers: [
          // ── AppBar ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.mainColor,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.mainColor,
                      AppColors.mainColor.withOpacity(0.75),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Status icon circle
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          _statusIcon(order.orderStatus),
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _statusLabel(order.orderStatus),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mã đơn #${order.id?.toString() ?? ''}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ── Timeline ──────────────────────────────
                  if (!isCancelled) ...[
                    _SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(
                            icon: Icons.timeline_rounded,
                            label: 'Trạng thái đơn hàng',
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: List.generate(_steps.length * 2 - 1, (i) {
                              if (i.isOdd) {
                                // connector line
                                final stepIdx = i ~/ 2;
                                final done = stepIdx < currentStep;
                                return Expanded(
                                  child: Container(
                                    height: 2,
                                    decoration: BoxDecoration(
                                      gradient: done
                                          ? LinearGradient(
                                              colors: [
                                                AppColors.mainColor,
                                                AppColors.mainColor,
                                              ],
                                            )
                                          : null,
                                      color: done
                                          ? null
                                          : const Color(0xFFE5E7EB),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                );
                              }
                              final stepIdx = i ~/ 2;
                              final (_, label, icon) = _steps[stepIdx];
                              final done = stepIdx <= currentStep;
                              final active = stepIdx == currentStep;
                              return Column(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: active ? 44 : 36,
                                    height: active ? 44 : 36,
                                    decoration: BoxDecoration(
                                      color: done
                                          ? AppColors.mainColor
                                          : const Color(0xFFE5E7EB),
                                      shape: BoxShape.circle,
                                      boxShadow: active
                                          ? [
                                              BoxShadow(
                                                color: AppColors.mainColor
                                                    .withOpacity(0.35),
                                                blurRadius: 10,
                                                spreadRadius: 2,
                                              ),
                                            ]
                                          : [],
                                    ),
                                    child: Icon(
                                      icon,
                                      color: done ? Colors.white : Colors.grey,
                                      size: active ? 22 : 18,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: done
                                          ? AppColors.mainColor
                                          : Colors.grey,
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ── Cancelled banner ─────────────────────
                  if (isCancelled) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cancel_rounded,
                            color: Color(0xFFEF4444),
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Đơn hàng đã bị huỷ',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFEF4444),
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Liên hệ hỗ trợ 0987654321 nếu cần giúp đỡ',
                                style: TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ── Summary row ───────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          icon: Icons.shopping_bag_rounded,
                          label: 'Số món',
                          value: '$totalItems',
                          color: const Color(0xFF6366F1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniStat(
                          icon: Icons.payments_rounded,
                          label: 'Tổng tiền',
                          value: '${fmt.format(order.orderAmount ?? 0)}đ',
                          color: AppColors.mainColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MiniStat(
                          icon: Icons.local_shipping_rounded,
                          label: 'Phí ship',
                          value: '${fmt.format(order.deliveryCharge ?? 0)}đ',
                          color: const Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (order.orderStatus == 'delivering')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: () => Get.to(
                          () => TrackingPage(order: order),
                          transition: Transition.downToUp,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.mainColor,
                                AppColors.mainColor.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.mainColor.withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.delivery_dining_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Theo dõi trực tiếp',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // ── Delivery info ─────────────────────────
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(
                          icon: Icons.location_on_rounded,
                          label: 'Thông tin giao hàng',
                        ),
                        const SizedBox(height: 14),
                        _InfoRow(
                          icon: Icons.person_rounded,
                          label: 'Người nhận',
                          value:
                              order.deliveryAddress?.contactPersonName ?? '—',
                        ),
                        const _Divider(),
                        _InfoRow(
                          icon: Icons.phone_rounded,
                          label: 'Số điện thoại',
                          value:
                              order.deliveryAddress?.contactPersonNumber ?? '—',
                        ),
                        const _Divider(),
                        _InfoRow(
                          icon: Icons.home_rounded,
                          label: 'Địa chỉ',
                          value: order.deliveryAddress?.address ?? '—',
                          multiline: true,
                        ),
                        if (order.orderNote != null &&
                            order.orderNote!.isNotEmpty) ...[
                          const _Divider(),
                          _InfoRow(
                            icon: Icons.notes_rounded,
                            label: 'Ghi chú',
                            value: order.orderNote!,
                            multiline: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Cart items ────────────────────────────
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(
                          icon: Icons.restaurant_menu_rounded,
                          label: 'Danh sách món',
                          trailing: Text(
                            '${order.cart?.length ?? 0} món',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.mainColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (order.cart == null || order.cart!.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'Không có sản phẩm',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          ...List.generate(order.cart!.length, (i) {
                            final item = order.cart![i];
                            final itemTotal =
                                (item.price ?? 0) * (item.quantity ?? 1);
                            return Column(
                              children: [
                                if (i > 0)
                                  const Divider(
                                    height: 1,
                                    color: Color(0xFFF3F4F6),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      // Food image / placeholder
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          color: const Color(0xFFFFF7ED),
                                        ),
                                        child:
                                            item.img != null &&
                                                item.img!.isNotEmpty
                                            ? ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                child: Image.network(
                                                  AppConstants.BASE_URL +
                                                      item.img!,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) =>
                                                      const Icon(
                                                        Icons.fastfood_rounded,
                                                        color: Color(
                                                          0xFFF97316,
                                                        ),
                                                        size: 26,
                                                      ),
                                                ),
                                              )
                                            : const Icon(
                                                Icons.fastfood_rounded,
                                                color: Color(0xFFF97316),
                                                size: 26,
                                              ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.name ?? '',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF1F2937),
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${fmt.format(item.price ?? 0)}đ / phần',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF9CA3AF),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.mainColor
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              'x${item.quantity ?? 1}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.mainColor,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${fmt.format(itemTotal)}đ',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF1F2937),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Price summary ─────────────────────────
                  _SectionCard(
                    child: Column(
                      children: [
                        _PriceRow(
                          label: 'Tạm tính',
                          value: fmt.format(order.orderAmount ?? 0),
                        ),
                        const _Divider(),
                        _PriceRow(
                          label: 'Phí giao hàng',
                          value: fmt.format(order.deliveryCharge ?? 0),
                        ),
                        const Divider(thickness: 1.5, color: Color(0xFFF3F4F6)),
                        _PriceRow(
                          label: 'Tổng cộng',
                          value:
                              '${fmt.format((order.orderAmount ?? 0) + (order.deliveryCharge ?? 0))}đ',
                          isTotal: true,
                          color: AppColors.mainColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reusable widgets ───────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  const _SectionTitle({required this.icon, required this.label, this.trailing});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.mainColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.mainColor, size: 17),
      ),
      const SizedBox(width: 10),
      Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1F2937),
        ),
      ),
      const Spacer(),
      if (trailing != null) trailing!,
    ],
  );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool multiline;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.multiline = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: multiline
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF9CA3AF)),
        const SizedBox(width: 10),
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: Color(0xFFF3F4F6));
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
        ),
      ],
    ),
  );
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final Color? color;
  const _PriceRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            color: isTotal ? const Color(0xFF1F2937) : const Color(0xFF6B7280),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
            color: color ?? const Color(0xFF1F2937),
          ),
        ),
      ],
    ),
  );
}



//.padLeft(6, '0')