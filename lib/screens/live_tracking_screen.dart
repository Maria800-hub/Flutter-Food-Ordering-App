import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class LiveTrackingScreen extends StatefulWidget {
  final String orderId;
  const LiveTrackingScreen({super.key, required this.orderId});
  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen>
    with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;
  OrderModel? _order;

  // Simulated rider position (replace with real Firestore realtime data)
  final LatLng _riderPos = const LatLng(31.5204, 74.3587);
  final LatLng _destination = const LatLng(31.5260, 74.3430);

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.85, end: 1.15)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _initMap();
    _listenOrder();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _initMap() {
    _markers.addAll([
      Marker(
        markerId: const MarkerId('rider'),
        position: _riderPos,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: const InfoWindow(title: 'Your Rider'),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: _destination,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'Your Location'),
      ),
    ]);
    _polylines.add(Polyline(
      polylineId: const PolylineId('route'),
      color: AppTheme.gold,
      width: 4,
      points: [_riderPos, _destination],
    ));
  }

  void _listenOrder() {
    FirebaseService.trackOrder(widget.orderId).listen((order) {
      if (mounted) setState(() => _order = order);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Stack(children: [
        // Google Map
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(
              (_riderPos.latitude + _destination.latitude) / 2,
              (_riderPos.longitude + _destination.longitude) / 2,
            ),
            zoom: 14,
          ),
          markers: _markers,
          polylines: _polylines,
          onMapCreated: (c) => _mapController = c,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapType: MapType.normal,
        ),

        // Back button
        SafeArea(
            child: Padding(
          padding: const EdgeInsets.all(16),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: AppTheme.bgWhite,
                    borderRadius: AppTheme.radiusMd,
                    boxShadow: AppTheme.cardShadow),
                child: const Icon(Icons.arrow_back_ios_new,
                    size: 16, color: AppTheme.textDark)),
          ),
        )),

        // Bottom panel
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.bgWhite,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: AppTheme.elevatedShadow,
            ),
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Handle
              Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                      color: AppTheme.divider,
                      borderRadius: AppTheme.radiusFull)),
              const SizedBox(height: 16),

              // Rider info
              Row(children: [
                ScaleTransition(
                    scale: _pulse,
                    child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.gold, width: 2)),
                        child: const Icon(Icons.delivery_dining_rounded,
                            color: AppTheme.gold, size: 28))),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Ahmed (Rider)',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppTheme.textDark)),
                      Row(children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: AppTheme.gold),
                        Text(' 4.8  •  Honda CD 70',
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: AppTheme.textMuted)),
                      ]),
                    ])),
                Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                        color: Color(0xFFE8F5E9),
                        borderRadius: AppTheme.radiusMd),
                    child: const Icon(Icons.phone_rounded,
                        color: AppTheme.success, size: 22)),
              ]),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // Status
              _statusRow(),
              const SizedBox(height: 16),

              // ETA
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: AppTheme.radiusMd,
                      border:
                          Border.all(color: AppTheme.gold.withOpacity(0.3))),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.access_time_rounded,
                            color: AppTheme.gold, size: 18),
                        const SizedBox(width: 8),
                        Text('Estimated arrival in ',
                            style: GoogleFonts.poppins(
                                fontSize: 13, color: AppTheme.textMuted)),
                        Text('15–20 min',
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.gold)),
                      ])),

              const SizedBox(height: 16),
              GoldButton(
                  label: 'Back to Home',
                  onTap: () => Navigator.pushNamedAndRemoveUntil(
                      context, '/home', (_) => false)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _statusRow() {
    final steps = ['Confirmed', 'Preparing', 'On the way', 'Delivered'];
    final currentStep = _order?.status == 'out_for_delivery'
        ? 2
        : _order?.status == 'delivered'
            ? 3
            : _order?.status == 'preparing'
                ? 1
                : 0;
    return Row(
        children: List.generate(steps.length, (i) {
      final done = i <= currentStep;
      final isLast = i == steps.length - 1;
      return Expanded(
          child: Row(children: [
        Expanded(
            child: Column(children: [
          AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                  color: done ? AppTheme.gold : AppTheme.bgInput,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: done ? AppTheme.gold : AppTheme.divider)),
              child: Icon(Icons.check_rounded,
                  size: 14, color: done ? Colors.white : Colors.transparent)),
          const SizedBox(height: 4),
          Text(steps[i],
              style: GoogleFonts.poppins(
                  fontSize: 9,
                  color: done ? AppTheme.gold : AppTheme.textMuted,
                  fontWeight: done ? FontWeight.w700 : FontWeight.w500),
              textAlign: TextAlign.center),
        ])),
        if (!isLast)
          Expanded(
              child: Container(
                  height: 2,
                  color: i < currentStep ? AppTheme.gold : AppTheme.divider)),
      ]));
    }));
  }
}
