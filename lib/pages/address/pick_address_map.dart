import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_application/base/custom_button.dart';
import 'package:flutter_application/controllers/location_controller.dart';
import 'package:flutter_application/pages/address/widgets/search_location_dialogue_page.dart';
import 'package:flutter_application/routes/route_helper.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PickAddressMap extends StatefulWidget {
  final bool fromSignup;
  final bool fromAddress;
  final GoogleMapController? googleMapController;
  const PickAddressMap({
    Key? key,
    required this.fromSignup,
    required this.fromAddress,
    this.googleMapController,
  }) : super(key: key);

  @override
  State<PickAddressMap> createState() => _PickAddressMapState();
}

class _PickAddressMapState extends State<PickAddressMap> {
  // ── Tọa độ nhà hàng — đổi thành vị trí thực tế của bạn ──────────────────
  static const double _restaurantLat = 21.0285;
  static const double _restaurantLng = 105.8542;
  static const double _maxDistanceKm = 10.0;

  late LatLng _initialPosition;
  late GoogleMapController _mapController;
  late CameraPosition _cameraPosition;

  // Khoảng cách hiện tại (km), null = chưa tính
  double? _currentDistanceKm;
  bool get _outOfRange =>
      _currentDistanceKm != null && _currentDistanceKm! > _maxDistanceKm;

  @override
  void initState() {
    super.initState();

    if (Get.find<LocationController>().addressList.isEmpty) {
      _initialPosition = const LatLng(21.0478, 105.7826);
      _cameraPosition = CameraPosition(target: _initialPosition, zoom: 17);
    } else {
      _initialPosition = LatLng(
        Get.find<LocationController>().getAddress['latitude'].toDouble(),
        Get.find<LocationController>().getAddress['longitude'].toDouble(),
      );

      _cameraPosition = CameraPosition(target: _initialPosition, zoom: 17);
    }


    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<LocationController>().setUpdateAddressData(true);
    });
  }

  // ── Tính khoảng cách Haversine (km) ──────────────────────────────────────
  double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  double _toRad(double deg) => deg * math.pi / 180;

  void _updateDistance(CameraPosition pos) {
    final dist = _haversineKm(
      _restaurantLat,
      _restaurantLng,
      pos.target.latitude,
      pos.target.longitude,
    );
    setState(() => _currentDistanceKm = dist);
  }

  void _showOutOfRangeSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: Color(0xFFFEF2F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_rounded,
                color: Color(0xFFEF4444),
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Ngoài vùng giao hàng',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Địa điểm này cách nhà hàng '
              '${_currentDistanceKm!.toStringAsFixed(1)} km, '
              'vượt quá phạm vi giao hàng ${_maxDistanceKm.toInt()} km.\n'
              'Vui lòng chọn địa điểm gần hơn.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mainColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Chọn địa điểm khác',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LocationController>(
      builder: (locationController) {
        return Scaffold(
          body: SafeArea(
            child: SizedBox(
              width: double.maxFinite,
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _initialPosition,
                      zoom: 17,
                    ),
                    zoomControlsEnabled: false,
                    onCameraMove: (CameraPosition pos) {
                      _cameraPosition = pos;
                      _updateDistance(pos);
                    },
                    onCameraIdle: () {
                      locationController.updatePosition(_cameraPosition, false);
                    },
                    onMapCreated: (GoogleMapController ctrl) {
                      _mapController = ctrl;
                    },
                  ),

                  Center(
                    child: locationController.loading
                        ? CircularProgressIndicator(color: AppColors.mainColor)
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_pin,
                                size: 40,
                                color: _outOfRange
                                    ? const Color(0xFFEF4444)
                                    : AppColors.mainColor,
                              ),
                              if (_currentDistanceKm != null)
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _outOfRange
                                        ? const Color(0xFFEF4444)
                                        : AppColors.mainColor,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _outOfRange
                                        ? '${_currentDistanceKm!.toStringAsFixed(1)} km — Ngoài vùng'
                                        : '${_currentDistanceKm!.toStringAsFixed(1)} km',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),

                  Positioned(
                    top: Dimensions.height45(context),
                    left: Dimensions.width20(context),
                    right: Dimensions.width20(context),
                    child: InkWell(
                      onTap: () => Get.dialog(
                        LocationDialogue(mapController: _mapController),
                      ),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.width10(context),
                        ),
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.mainColor,
                          borderRadius: BorderRadius.circular(
                            Dimensions.radius20(context) / 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 25,
                              color: AppColors.yellowColor,
                            ),
                            Expanded(
                              child: Text(
                                locationController.pickPlacemark.name ?? '',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: Dimensions.font16(context),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: Dimensions.width10(context)),
                            const Icon(
                              Icons.search,
                              size: 25,
                              color: Colors.yellow,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  if (_outOfRange)
                    Positioned(
                      bottom: 140,
                      left: Dimensions.width20(context),
                      right: Dimensions.width20(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Color(0xFFEF4444),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Ngoài vùng giao hàng (>${_maxDistanceKm.toInt()} km)',
                                style: const TextStyle(
                                  color: Color(0xFFB91C1C),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  Positioned(
                    bottom: 80,
                    left: Dimensions.width20(context),
                    right: Dimensions.width20(context),
                    child: locationController.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : CustomButton(
                            buttonText: _outOfRange
                                ? 'Ngoài vùng giao hàng (${_currentDistanceKm!.toStringAsFixed(1)} km)'
                                : locationController.inZone
                                ? widget.fromAddress
                                      ? 'Chọn địa điểm này'
                                      : 'Pick Location'
                                : 'Dịch vụ không phục vụ tại khu vực này',
                            onPressed:
                                (locationController.buttonDisabled ||
                                    locationController.loading ||
                                    _outOfRange)
                                ? () {
                                    if (_outOfRange) _showOutOfRangeSheet();
                                  }
                                : () {
                                    if (locationController
                                                .pickPosition
                                                .latitude !=
                                            0 &&
                                        locationController.pickPlacemark.name !=
                                            null) {
                                      if (widget.fromAddress) {
                                        // ✅ Gọi setAddAddressData trước, không cần check googleMapController
                                        locationController.setAddAddressData();

                                        if (widget.googleMapController !=
                                            null) {
                                          widget.googleMapController!
                                              .moveCamera(
                                                CameraUpdate.newCameraPosition(
                                                  CameraPosition(
                                                    target: LatLng(
                                                      locationController
                                                          .pickPosition
                                                          .latitude,
                                                      locationController
                                                          .pickPosition
                                                          .longitude,
                                                    ),
                                                  ),
                                                ),
                                              );
                                        }
                                        Get.toNamed(
                                          RouteHelper.getAddAddressPage(),
                                        );
                                      }
                                    }
                                  },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
