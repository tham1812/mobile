import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_application/controllers/order_controller.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter_application/models/order_model.dart';
import 'package:flutter_application/utils/app_constants.dart';
import 'package:flutter_application/utils/colors.dart';
import 'package:flutter_application/utils/dimensions.dart';
import 'package:get/get.dart';

class TrackingPage extends StatefulWidget {
  final OrderModel order;
  const TrackingPage({Key? key, required this.order}) : super(key: key);

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage>
    with TickerProviderStateMixin {
  // ── Map & WebSocket ────────────────────────────────────────────────────────
  final MapController _mapController = MapController();
  WebSocketChannel? _channel;

  // ── State ──────────────────────────────────────────────────────────────────
  LatLng? _shipperPos;
  LatLng? _destPos;
  LatLng? _restaurantPos;
  List<LatLng> _routePoints = [];
  List<LatLng> _traveledPoints = [];

  double _progress = 0;
  int _etaSeconds = 0;
  bool _arrived = false;
  bool _connecting = true;
  String _statusText = 'Đang kết nối...';
  String _errorMsg = '';

  // ── Animation ─────────────────────────────────────────────────────────────
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  AnimationController? _moveController;
  LatLng? _prevShipperPos;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(_pulseController);

    _destPos = LatLng(
      widget.order.deliveryAddress?.latitude ?? 21.0245,
      widget.order.deliveryAddress?.longitude ?? 105.8412,
    );

    _connectWebSocket();
  }

  @override
  void dispose() {
    _channel?.sink.close();
    _pulseController.dispose();
    _moveController?.dispose();
    super.dispose();
  }

  // ── WebSocket ──────────────────────────────────────────────────────────────
  void _connectWebSocket() {
    final wsUrl = AppConstants.BASE_URL
        .replaceFirst('http', 'ws')
        .replaceFirst('https', 'wss');

    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('$wsUrl/api/v1/tracking/order/${widget.order.id}/ws'),
      );

      _channel!.stream.listen(
        (data) {
          final msg = jsonDecode(data as String) as Map<String, dynamic>;
          _handleMessage(msg);
        },
        onError: (e) {
          setState(() {
            _connecting = false;
            _errorMsg = 'Lỗi kết nối: $e';
          });
        },
        onDone: () {
          if (!_arrived && mounted) {
            setState(() => _statusText = 'Mất kết nối, đang thử lại...');
            Future.delayed(const Duration(seconds: 3), _connectWebSocket);
          }
        },
      );
    } catch (e) {
      setState(() {
        _connecting = false;
        _errorMsg = 'Không thể kết nối server';
      });
    }
  }

  void _handleMessage(Map<String, dynamic> msg) {
    if (!mounted) return;
    final type = msg['type'] as String;

    switch (type) {
      case 'init':
        final shipLat = (msg['shipper_lat'] as num).toDouble();
        final shipLng = (msg['shipper_lng'] as num).toDouble();
        final destLat = (msg['dest_lat'] as num).toDouble();
        final destLng = (msg['dest_lng'] as num).toDouble();

        setState(() {
          _connecting = false;
          _restaurantPos = LatLng(shipLat, shipLng);
          _shipperPos = LatLng(shipLat, shipLng);
          _destPos = LatLng(destLat, destLng);
          _etaSeconds = (msg['eta_seconds'] as num).toInt();
          _statusText = 'Shipper đang trên đường...';
          _routePoints = [LatLng(shipLat, shipLng), LatLng(destLat, destLng)];
          _traveledPoints = [LatLng(shipLat, shipLng)];
        });

        // Fit bản đồ để thấy cả 2 điểm
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted && _restaurantPos != null && _destPos != null) {
            _fitBounds(_restaurantPos!, _destPos!);
          }
        });
        break;

      case 'location':
        final newLat = (msg['lat'] as num).toDouble();
        final newLng = (msg['lng'] as num).toDouble();
        final newPos = LatLng(newLat, newLng);

        setState(() {
          _prevShipperPos = _shipperPos;
          _shipperPos = newPos;
          _progress = (msg['progress'] as num).toDouble();
          _etaSeconds = (msg['eta_seconds'] as num).toInt();
          _traveledPoints = [..._traveledPoints, newPos];
          if (_traveledPoints.length > 100) {
            _traveledPoints = _traveledPoints.sublist(
              _traveledPoints.length - 100,
            );
          }
        });
        break;

      case 'arrived':
        setState(() {
          _arrived = true;
          _progress = 100;
          _etaSeconds = 0;
          _statusText = '🎉 Shipper đã đến nơi!';
        });
        _pulseController.stop();
        _showArrivedDialog();
        break;

      case 'error':
        setState(() {
          _connecting = false;
          _errorMsg = msg['message'] ?? 'Lỗi không xác định';
        });
        break;
    }
  }

  void _fitBounds(LatLng a, LatLng b) {
    final bounds = LatLngBounds(a, b);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(80)),
    );
  }

  void _showArrivedDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text(
              'Đã giao hàng!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Đơn hàng #${widget.order.id} đã được giao thành công.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF6B7280)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Cập nhật trạng thái đơn thành 'delivered' trước khi đóng
              try {
                final updated = await Get.find<OrderController>()
                    .updateOrderStatus(widget.order.id, 'delivered');
                if (updated) {
                  Get.snackbar('Đơn hàng', 'Đơn hàng đã được cập nhật: Đã giao',
                      snackPosition: SnackPosition.BOTTOM);
                }
              } catch (_) {}
              // Close dialog and page
              Get.back();
              Get.back();
            },
            child: Text(
              'Đóng',
              style: TextStyle(
                color: AppColors.mainColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _etaText {
    if (_etaSeconds <= 0) return 'Sắp đến';
    if (_etaSeconds < 60) return '$_etaSeconds giây';
    final mins = (_etaSeconds / 60).ceil();
    return '$mins phút';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Bản đồ ────────────────────────────────────────────────────────
          _buildMap(),

          // ── Top bar ────────────────────────────────────────────────────────
          _buildTopBar(context),

          // ── Bottom info card ───────────────────────────────────────────────
          Positioned(bottom: 0, left: 0, right: 0, child: _buildBottomCard()),

          // ── Connecting overlay ────────────────────────────────────────────
          if (_connecting) _buildConnectingOverlay(),

          // ── Error overlay ─────────────────────────────────────────────────
          if (_errorMsg.isNotEmpty && !_connecting) _buildErrorOverlay(),
        ],
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _destPos ?? const LatLng(21.0285, 105.8542),
        initialZoom: 14,
      ),
      children: [
        // OpenStreetMap tiles
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.flutter_application',
        ),

        // Đường đi đầy đủ (mờ)
        if (_routePoints.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _routePoints,
                strokeWidth: 4,
                color: AppColors.mainColor.withOpacity(0.25),
              ),
            ],
          ),

        // Đường đã đi (đậm)
        if (_traveledPoints.length >= 2)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _traveledPoints,
                strokeWidth: 4,
                color: AppColors.mainColor,
                strokeCap: StrokeCap.round,
              ),
            ],
          ),

        // Markers
        MarkerLayer(
          markers: [
            // Điểm đến (nhà khách)
            if (_destPos != null)
              Marker(
                point: _destPos!,
                width: 48,
                height: 56,
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF22C55E).withOpacity(0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.home_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    // Pin tail
                    Container(
                      width: 2,
                      height: 8,
                      color: const Color(0xFF22C55E),
                    ),
                  ],
                ),
              ),

            // Nhà hàng
            if (_restaurantPos != null)
              Marker(
                point: _restaurantPos!,
                width: 36,
                height: 36,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.store_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),

            // Shipper (pulse)
            if (_shipperPos != null && !_arrived)
              Marker(
                point: _shipperPos!,
                width: 56,
                height: 56,
                child: AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (_, __) => Stack(
                    alignment: Alignment.center,
                    children: [
                      // Pulse ring
                      Container(
                        width: 56 * _pulseAnimation.value,
                        height: 56 * _pulseAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.mainColor.withOpacity(0.15),
                        ),
                      ),
                      // Shipper icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.mainColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.mainColor.withOpacity(0.4),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                          border: Border.all(color: Colors.white, width: 2.5),
                        ),
                        child: const Icon(
                          Icons.delivery_dining_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          bottom: 12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black.withOpacity(0.55), Colors.transparent],
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Theo dõi đơn hàng',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                    ),
                  ),
                  Text(
                    'Mã đơn #${widget.order.id}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 12,
                      shadows: const [
                        Shadow(blurRadius: 4, color: Colors.black54),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Nút fit lại bản đồ
            if (_shipperPos != null && _destPos != null)
              GestureDetector(
                onTap: () => _fitBounds(_shipperPos!, _destPos!),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.fit_screen_rounded,
                    size: 18,
                    color: AppColors.mainColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Status + ETA
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _arrived
                      ? const Color(0xFF22C55E)
                      : AppColors.mainColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _arrived
                      ? Icons.check_rounded
                      : Icons.delivery_dining_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusText,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    if (!_arrived)
                      Text(
                        'Dự kiến: $_etaText',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                  ],
                ),
              ),
              // ETA badge
              if (!_arrived)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mainColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _etaText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mainColor,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // Progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tiến độ giao hàng',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9CA3AF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${_progress.toInt()}%',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.mainColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progress / 100,
                  backgroundColor: const Color(0xFFF3F4F6),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.mainColor,
                  ),
                  minHeight: 6,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Địa chỉ giao
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                color: AppColors.mainColor,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.order.deliveryAddress?.address ?? 'Địa chỉ giao hàng',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: const Color(0xFF6366F1), label: 'Nhà hàng'),
              const SizedBox(width: 16),
              _LegendDot(color: AppColors.mainColor, label: 'Shipper'),
              const SizedBox(width: 16),
              _LegendDot(color: const Color(0xFF22C55E), label: 'Điểm đến'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConnectingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.4),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.mainColor),
              const SizedBox(height: 16),
              const Text(
                'Đang kết nối với shipper...',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 48,
              color: Color(0xFFEF4444),
            ),
            const SizedBox(height: 12),
            const Text(
              'Không thể theo dõi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              _errorMsg,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                setState(() {
                  _errorMsg = '';
                  _connecting = true;
                });
                _connectWebSocket();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mainColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Thử lại',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Legend dot ────────────────────────────────────────────────────────────────
class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
      ),
    ],
  );
}



// onPressed: () async {
//               // Cập nhật trạng thái đơn thành 'delivered' trước khi đóng
//               try {
//                 final updated = await Get.find<OrderController>()
//                     .updateOrderStatus(widget.order.id, 'delivered');
//                 if (updated) {
//                   Get.snackbar('Đơn hàng', 'Đơn hàng đã được cập nhật: Đã giao',
//                       snackPosition: SnackPosition.BOTTOM);
//                 }
//               } catch (_) {}
//               // Close dialog and page
//               Get.back();
//               Get.back();