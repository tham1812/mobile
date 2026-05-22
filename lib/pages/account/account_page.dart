import 'package:flutter/material.dart';
import 'package:flutter_application/base/custom_loader.dart';
import 'package:flutter_application/controllers/auth_controller.dart';
import 'package:flutter_application/controllers/cart_controller.dart';
import 'package:flutter_application/controllers/location_controller.dart';
import 'package:flutter_application/controllers/user_controller.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:get/get.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    bool _userLoggedIn = Get.find<AuthController>().userLoggedIn();
    if (_userLoggedIn) {
      Get.find<UserController>().getUserInfo();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: GetBuilder<UserController>(
        builder: (userController) {
          bool isLoggedIn = Get.find<AuthController>().userLoggedIn();
          var user = userController.userModel;

          if (isLoggedIn && userController.isLoading) {
            return const CustomLoader();
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppColors.mainColor,
                automaticallyImplyLeading: false,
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
                          const SizedBox(height: 20),
                          // Avatar circle
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.2),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.5),
                                width: 2.5,
                              ),
                            ),
                            child: isLoggedIn
                                ? Center(
                                    child: Text(
                                      (user?.name ?? 'U')
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 36,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.person_rounded,
                                    color: Colors.white,
                                    size: 44,
                                  ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isLoggedIn
                                ? user?.name ?? 'Người dùng'
                                : 'Chưa đăng nhập',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          if (isLoggedIn && user?.email != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              user!.email!,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.75),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                title: const Text(
                  'Tài khoản',
                  style: TextStyle(
                    color: Colors.white,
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
                      if (isLoggedIn) ...[
                        _SectionLabel(label: 'Thông tin cá nhân'),
                        const SizedBox(height: 10),
                        _InfoCard(
                          children: [
                            _InfoTile(
                              icon: Icons.person_rounded,
                              iconBg: AppColors.mainColor,
                              label: 'Họ tên',
                              value: user?.name ?? '—',
                            ),
                            const _TileDivider(),
                            _InfoTile(
                              icon: Icons.phone_rounded,
                              iconBg: const Color(0xFF10B981),
                              label: 'Số điện thoại',
                              value: user?.phone ?? '—',
                            ),
                            const _TileDivider(),
                            _InfoTile(
                              icon: Icons.email_rounded,
                              iconBg: const Color(0xFF6366F1),
                              label: 'Email',
                              value: user?.email ?? '—',
                            ),
                          ],
                        ),

                        SizedBox(height: Dimensions.height20(context)),

                        _SectionLabel(label: 'Địa chỉ giao hàng'),
                        const SizedBox(height: 10),
                        GetBuilder<LocationController>(
                          builder: (locationController) {
                            final hasAddress =
                                _userLoggedIn &&
                                locationController.addressList.isNotEmpty;
                            return _InfoCard(
                              children: [
                                GestureDetector(
                                  onTap: () => Get.toNamed(
                                    RouteHelper.getAddAddressPage(),
                                  ),
                                  child: _InfoTile(
                                    icon: Icons.location_on_rounded,
                                    iconBg: AppColors.mainColor,
                                    label: 'Địa chỉ',
                                    value: hasAddress
                                        ? locationController
                                              .addressList
                                              .last
                                              .address
                                        : 'Thêm địa chỉ của bạn',
                                    valueColor: hasAddress
                                        ? const Color(0xFF1F2937)
                                        : AppColors.mainColor,
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        SizedBox(height: Dimensions.height20(context)),
                      ] else ...[
                        Center(
                          child: Column(
                            children: [
                              SizedBox(
                                height: Dimensions.height20(context) * 2,
                              ),
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.mainColor.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.lock_rounded,
                                  size: 36,
                                  color: AppColors.mainColor,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Đăng nhập để xem thông tin',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Quản lý đơn hàng và địa chỉ giao hàng',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              SizedBox(
                                height: Dimensions.height20(context) * 2,
                              ),
                            ],
                          ),
                        ),
                      ],

                      _SectionLabel(
                        label: isLoggedIn ? 'Tài khoản' : 'Bắt đầu',
                      ),
                      const SizedBox(height: 10),
                      _InfoCard(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (isLoggedIn) {
                                _showLogoutDialog(context);
                              } else {
                                Get.toNamed(RouteHelper.getSignInPage());
                              }
                            },
                            child: _InfoTile(
                              icon: isLoggedIn
                                  ? Icons.logout_rounded
                                  : Icons.login_rounded,
                              iconBg: isLoggedIn
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFF22C55E),
                              label: isLoggedIn ? 'Đăng xuất' : 'Đăng nhập',
                              value: isLoggedIn
                                  ? 'Thoát khỏi tài khoản'
                                  : 'Đăng nhập vào tài khoản',
                              valueColor: isLoggedIn
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFF22C55E),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: Dimensions.height20(context) * 2),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Đăng xuất',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: const Text('Bạn có chắc muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Huỷ',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              // Chỉ xóa token + session, GIỮ LẠI cart để restore khi login lại
              Get.find<AuthController>().clearSharedData();
              // Xóa cart khỏi UI (vẫn còn trong SharedPreferences)
              Get.find<CartController>().clear();
              // Xóa địa chỉ khỏi UI (sẽ fetch lại từ server khi login)
              //Get.find<LocationController>().clearAddressList();
              // KHÔNG gọi clearCartHistory() và removeCartSharedPreferences()
              Get.offAllNamed(RouteHelper.getInitial());
            },
            child: const Text(
              'Đăng xuất',
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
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
    child: Column(children: children),
  );
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;

  const _InfoTile({
    required this.icon,
    required this.iconBg,
    required this.label,
    required this.value,
    this.valueColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: iconBg, size: 18),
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
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 64, color: Color(0xFFF3F4F6));
}
