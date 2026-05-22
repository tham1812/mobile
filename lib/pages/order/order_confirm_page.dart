import 'package:flutter/material.dart';
import 'package:flutter_application/base/custom_loader.dart';
import 'package:flutter_application/base/show_custom_snackbar.dart';
import 'package:flutter_application/controllers/cart_controller.dart';
import 'package:flutter_application/controllers/location_controller.dart';
import 'package:flutter_application/controllers/order_controller.dart';
import 'package:flutter_application/controllers/user_controller.dart';
import 'package:flutter_application/models/place_order_model.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class OrderConfirmPage extends StatefulWidget {
  const OrderConfirmPage({Key? key}) : super(key: key);

  @override
  State<OrderConfirmPage> createState() => _OrderConfirmPageState();
}

class _OrderConfirmPageState extends State<OrderConfirmPage> {
  final fmt = NumberFormat('#,###', 'vi_VN');

  // Controllers cho các field có thể sửa
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _noteController;

  bool _isPlacing = false;

  @override
  void initState() {
    super.initState();
    final user = Get.find<UserController>().userModel;
    final location = Get.find<LocationController>();
    final hasAddr = location.addressList.isNotEmpty;

    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _addressController = TextEditingController(
      text: hasAddr ? location.addressList.last.address : '',
    );
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _placeOrder() async {
    // Validate
    if (_nameController.text.trim().isEmpty) {
      showCustomSnackBar(
        'Vui lòng nhập tên người nhận',
        title: 'Thiếu thông tin',
      );
      return;
    }
    if (_phoneController.text.trim().isEmpty) {
      showCustomSnackBar(
        'Vui lòng nhập số điện thoại',
        title: 'Thiếu thông tin',
      );
      return;
    }
    if (_addressController.text.trim().isEmpty) {
      showCustomSnackBar(
        'Vui lòng nhập địa chỉ giao hàng',
        title: 'Thiếu thông tin',
      );
      return;
    }

    setState(() => _isPlacing = true);

    final cartController = Get.find<CartController>();
    final locationController = Get.find<LocationController>();
    final hasAddr = locationController.addressList.isNotEmpty;

    final lat = hasAddr ? locationController.addressList.last.latitude : 0.0;
    final lng = hasAddr ? locationController.addressList.last.longitude : 0.0;

    final placeOrder = PlaceOrderModel(
      cart: cartController.getItems,
      orderAmount: cartController.totalAmount.toDouble(),
      orderNote: _noteController.text.trim(),
      distance: 10.0,
      latitude: lat,
      longitude: lng,
      address: _addressController.text.trim(),
      contactPersonName: _nameController.text.trim(),
      contactPersonNumber: _phoneController.text.trim(),
    );

    Get.find<OrderController>().placeOrder(placeOrder, _callBack);
  }

  void _callBack(bool isSuccess, String message, String orderId) {
    setState(() => _isPlacing = false);
    if (isSuccess) {
      Get.find<CartController>().clear();
      Get.find<CartController>().removeCartSharedPreferences();
      Get.find<CartController>().addToHistory();
      Get.offNamed(RouteHelper.getOrderSuccessPage(orderId, 'success'));
    } else {
      showCustomSnackBar(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final cartItems = cartController.getItems;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: _isPlacing
          ? const CustomLoader()
          : CustomScrollView(
              slivers: [
                // ── AppBar ──────────────────────────────────────────────
                SliverAppBar(
                  pinned: true,
                  backgroundColor: AppColors.mainColor,
                  leading: GestureDetector(
                    onTap: () => Get.back(),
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
                  title: const Text(
                    'Xác nhận đơn hàng',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(Dimensions.width20(context)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Danh sách món ──────────────────────────────
                        _SectionLabel(label: 'Danh sách món'),
                        const SizedBox(height: 10),
                        _Card(
                          child: Column(
                            children: [
                              ...List.generate(cartItems.length, (i) {
                                final item = cartItems[i];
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
                                        horizontal: 4,
                                      ),
                                      child: Row(
                                        children: [
                                          // Ảnh
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.network(
                                              AppConstants.BASE_URL +
                                                  (item.img ?? ''),
                                              width: 50,
                                              height: 50,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  Container(
                                                    width: 50,
                                                    height: 50,
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xFFFFF7ED,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Icon(
                                                      Icons.fastfood_rounded,
                                                      color:
                                                          AppColors.mainColor,
                                                      size: 24,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          // Tên + giá
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.name ?? '',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF1F2937),
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  '${fmt.format(item.price ?? 0)}₫ / phần',
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: Color(0xFF9CA3AF),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          // Số lượng + thành tiền
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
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
                                                '${fmt.format((item.price ?? 0) * (item.quantity ?? 1))}₫',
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
                              const Divider(
                                height: 1,
                                color: Color(0xFFF3F4F6),
                              ),
                              // Tổng tiền
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Tổng cộng',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${fmt.format(cartController.totalAmount)}₫',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                        color: AppColors.mainColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Dimensions.height20(context)),

                        // ── Thông tin người nhận (có thể sửa) ──────────
                        Row(
                          children: [
                            const _SectionLabel(label: 'Thông tin người nhận'),
                            const Spacer(),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _Card(
                          child: Column(
                            children: [
                              _EditableField(
                                icon: Icons.person_rounded,
                                iconColor: AppColors.mainColor,
                                label: 'Họ tên',
                                controller: _nameController,
                                keyboardType: TextInputType.name,
                              ),
                              const Divider(
                                height: 1,
                                color: Color(0xFFF3F4F6),
                              ),
                              _EditableField(
                                icon: Icons.phone_rounded,
                                iconColor: const Color(0xFF10B981),
                                label: 'Số điện thoại',
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Dimensions.height20(context)),

                        // ── Địa chỉ giao hàng (có thể sửa) ────────────
                        const _SectionLabel(label: 'Địa chỉ giao hàng'),
                        const SizedBox(height: 10),
                        _Card(
                          child: Column(
                            children: [
                              _EditableField(
                                icon: Icons.location_on_rounded,
                                iconColor: const Color(0xFFEF4444),
                                label: 'Địa chỉ',
                                controller: _addressController,
                                keyboardType: TextInputType.streetAddress,
                                maxLines: 2,
                              ),
                              // Nút chọn lại địa chỉ từ map
                              const Divider(
                                height: 1,
                                color: Color(0xFFF3F4F6),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  await Get.toNamed(
                                    RouteHelper.getAddAddressPage(),
                                  );
                                  // Sau khi về, cập nhật lại địa chỉ
                                  final loc = Get.find<LocationController>();
                                  if (loc.addressList.isNotEmpty) {
                                    setState(() {
                                      _addressController.text =
                                          loc.addressList.last.address;
                                    });
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.map_rounded,
                                        color: AppColors.mainColor,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Chọn lại từ bản đồ',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: AppColors.mainColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.mainColor,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Dimensions.height20(context)),

                        // ── Ghi chú ────────────────────────────────────
                        const _SectionLabel(label: 'Ghi chú (tuỳ chọn)'),
                        const SizedBox(height: 10),
                        _Card(
                          child: _EditableField(
                            icon: Icons.notes_rounded,
                            iconColor: const Color(0xFF6366F1),
                            label: 'Ghi chú cho shipper',
                            controller: _noteController,
                            maxLines: 3,
                            hint:
                                'VD: Gọi điện trước khi giao, để trước cổng...',
                          ),
                        ),

                        SizedBox(height: Dimensions.height20(context)),

                        // ── Tóm tắt thanh toán ─────────────────────────
                        const _SectionLabel(label: 'Tóm tắt thanh toán'),
                        const SizedBox(height: 10),
                        _Card(
                          child: Column(
                            children: [
                              _SummaryRow(
                                label: 'Tạm tính',
                                value:
                                    '${fmt.format(cartController.totalAmount)}₫',
                              ),
                              const Divider(
                                height: 1,
                                color: Color(0xFFF3F4F6),
                              ),
                              const _SummaryRow(
                                label: 'Phí giao hàng',
                                value: '10.000₫',
                              ),
                              const Divider(
                                height: 1.5,
                                color: Color(0xFFE5E7EB),
                              ),
                              _SummaryRow(
                                label: 'Tổng cộng',
                                value:
                                    '${fmt.format(cartController.totalAmount + 10000)}₫',
                                isTotal: true,
                                color: AppColors.mainColor,
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Dimensions.height20(context) * 4),
                      ],
                    ),
                  ),
                ),
              ],
            ),

      // ── Nút đặt hàng ─────────────────────────────────────────────────
      bottomNavigationBar: _isPlacing
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(
                Dimensions.width20(context),
                16,
                Dimensions.width20(context),
                Dimensions.height20(context) + 8,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: GestureDetector(
                onTap: _placeOrder,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: AppColors.mainColor,
                    borderRadius: BorderRadius.circular(
                      Dimensions.radius20(context),
                    ),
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
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      BigText(text: 'Xác nhận đặt hàng', color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

// ── Reusable widgets ──────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Text(
    label.toUpperCase(),
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: Color(0xFF9CA3AF),
      letterSpacing: 0.8,
    ),
  );
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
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

class _EditableField extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final int maxLines;
  final String? hint;

  const _EditableField({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.hint,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: maxLines > 1
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(top: maxLines > 1 ? 8 : 0),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 17),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF9CA3AF),
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                maxLines: maxLines,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F2937),
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  hintText: hint,
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFD1D5DB),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.edit_rounded, size: 14, color: Color(0xFFD1D5DB)),
      ],
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final Color? color;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 14 : 13,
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
