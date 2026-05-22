import 'package:flutter/material.dart';
import 'package:flutter_application/controllers/auth_controller.dart';
import 'package:flutter_application/controllers/location_controller.dart';
import 'package:flutter_application/controllers/user_controller.dart';
import 'package:flutter_application/models/address_model.dart';
import 'package:flutter_application/pages/address/pick_address_map.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:flutter_application/widgets/app_text_field.dart';
import 'package:flutter_application/widgets/big_text.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  TextEditingController _addressController = TextEditingController();
  final TextEditingController _contactPersonName = TextEditingController();
  final TextEditingController _contactPersonNumber = TextEditingController();
  late bool _isLogged;
  CameraPosition _cameraPosition = const CameraPosition(
    target: LatLng(21.0478, 105.7826),
    zoom: 17,
  );
  late LatLng _initialPosition = const LatLng(21.0478, 105.7826);

  @override
  void initState() {
    super.initState();
    _isLogged = Get.find<AuthController>().userLoggedIn();

    if (_isLogged) {
      Get.find<UserController>().getUserInfo();
    }
    if (Get.find<LocationController>().addressList.isNotEmpty) {
      if (Get.find<LocationController>().getUserAddressFromLocalStorage() ==
          '') {
        Get.find<LocationController>().saveUserAddress(
          Get.find<LocationController>().addressList.last,
        );
      }
      Get.find<LocationController>().getUserAddress();
      _cameraPosition = CameraPosition(
        target: LatLng(
          Get.find<LocationController>().getAddress['latitude'].toDouble(),
          Get.find<LocationController>().getAddress['longitude'].toDouble(),
        ),
      );
      _initialPosition = LatLng(
        Get.find<LocationController>().getAddress['latitude'].toDouble(),
        Get.find<LocationController>().getAddress['longitude'].toDouble(),
      );
      _addressController.text =
          Get.find<LocationController>().getAddress['address'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin'),
        backgroundColor: AppColors.mainColor,
      ),
      body: GetBuilder<UserController>(
        builder: (userController) {
          if (userController.userModel != null &&
              _contactPersonName.text.isEmpty &&
              _contactPersonNumber.text.isEmpty) {
            _contactPersonName.text = '${userController.userModel?.name}';
            _contactPersonNumber.text = '${userController.userModel?.phone}';
            if (Get.find<LocationController>().addressList.isNotEmpty) {
              _addressController.text = Get.find<LocationController>()
                  .getUserAddress()
                  .address;
            }
          }
          return GetBuilder<LocationController>(
            builder: (locationController) {
              _addressController.text =
                  '${locationController.placemark.name ?? ''}'
                  ' ${locationController.placemark.locality ?? ''}'
                  ' ${locationController.placemark.postalCode ?? ''}'
                  ' ${locationController.placemark.country ?? ''}';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mini map
                  Container(
                    height: 140,
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.only(left: 5, right: 5, top: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(width: 2, color: AppColors.mainColor),
                    ),
                    child: Stack(
                      children: [
                        GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _initialPosition,
                            zoom: 17,
                          ),
                          onTap: (latLng) => Get.toNamed(
                            RouteHelper.getPickAddressPage(),
                            arguments: PickAddressMap(
                              fromSignup: false,
                              fromAddress: true,
                              googleMapController:
                                  locationController.mapController,
                            ),
                          ),
                          zoomControlsEnabled: false,
                          compassEnabled: false,
                          indoorViewEnabled: true,
                          mapToolbarEnabled: false,
                          onCameraIdle: () => locationController.updatePosition(
                            _cameraPosition,
                            true,
                          ),
                          onMapCreated: (GoogleMapController ctrl) =>
                              locationController.setMapController(ctrl),
                          onCameraMove: (pos) => _cameraPosition = pos,
                          myLocationEnabled: true,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: Dimensions.height20(context)),
                  Padding(
                    padding: EdgeInsets.only(left: Dimensions.width20(context)),
                    child: BigText(text: 'Địa chỉ nhận hàng'),
                  ),
                  SizedBox(height: Dimensions.height10(context)),
                  AppTextField(
                    textController: _addressController,
                    hintText: 'Địa chỉ của bạn',
                    icon: Icons.map,
                  ),

                  SizedBox(height: Dimensions.height20(context)),
                  Padding(
                    padding: EdgeInsets.only(left: Dimensions.width20(context)),
                    child: BigText(text: 'Tên người nhận'),
                  ),
                  SizedBox(height: Dimensions.height10(context)),
                  AppTextField(
                    textController: _contactPersonName,
                    hintText: 'Tên',
                    icon: Icons.person,
                  ),

                  SizedBox(height: Dimensions.height20(context)),
                  Padding(
                    padding: EdgeInsets.only(left: Dimensions.width20(context)),
                    child: BigText(text: 'Số điện thoại'),
                  ),
                  SizedBox(height: Dimensions.height10(context)),
                  AppTextField(
                    textController: _contactPersonNumber,
                    hintText: 'Số điện thoại',
                    icon: Icons.phone,
                  ),
                ],
              );
            },
          );
        },
      ),

      // ── Bottom bar ──────────────────────────────────────────────────────────
      bottomNavigationBar: GetBuilder<LocationController>(
        builder: (locationController) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: Dimensions.height20(context) * 8,
                padding: EdgeInsets.symmetric(
                  vertical: Dimensions.height20(context),
                  horizontal: Dimensions.width20(context),
                ),
                decoration: BoxDecoration(
                  color: AppColors.buttonBackgroundColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Dimensions.radius20(context) * 2),
                    topRight: Radius.circular(Dimensions.radius20(context) * 2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        final addressModel = AddressModel(
                          contactPersonName: _contactPersonName.text,
                          contactPersonNumber: _contactPersonNumber.text,
                          address: _addressController.text,
                          latitude: locationController.position?.latitude ?? 0,
                          longitude:
                              locationController.position?.longitude ?? 0,
                        );

                        locationController.addAddress(addressModel).then((
                          responseModel,
                        ) {
                          if (responseModel.isSuccess) {
                            Get.snackbar(
                              'Địa chỉ',
                              'Đã lưu địa chỉ thành công',
                            );

                            // ── Pop về trang trước AddAddressPage ─────────────
                            // Xóa cả AddAddressPage lẫn PickAddressMap (nếu có)
                            // khỏi stack, quay về trang đã gọi addAddress
                            Get.until(
                              (route) =>
                                  route.settings.name !=
                                      RouteHelper.addAddress &&
                                  route.settings.name !=
                                      RouteHelper.pickAddressMap,
                            );
                          } else {
                            Get.snackbar('Địa chỉ', 'Không thể lưu địa chỉ');
                          }
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: Dimensions.height20(context),
                          horizontal: Dimensions.width30(context),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mainColor,
                          borderRadius: BorderRadius.circular(
                            Dimensions.radius20(context),
                          ),
                        ),
                        child: BigText(
                          text: 'Lưu địa chỉ',
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
