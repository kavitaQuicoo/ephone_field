import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/utils/vehicle_assets.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_vehicle_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle.dart';
import 'package:quicoo_driver_app/features/map/nb_mp_widget.dart';

class FareInfoScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? extraData;

  const FareInfoScreen({super.key, this.extraData});

  @override
  ConsumerState<FareInfoScreen> createState() => _FareInfoScreenState();
}

class _FareRow extends StatelessWidget {
  final String label;
  final dynamic amount;

  const _FareRow({
    Key? key,
    required this.label,
    required this.amount,
  }) : super(key: key);

  String _formatAmount(dynamic amount) {
    if (amount == null) return '\$0.00';
    return '\$${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500,
              fontSize: 14,
              letterSpacing: 0,
            ),
          ),
          Text(_formatAmount(amount), style: AppStyles.bodyText2),
        ],
      ),
    );
  }
}

class _FareInfoScreenState extends ConsumerState<FareInfoScreen> {
  late final PageController _pageController;
  int _currentVehicleIndex = 0;
  List<Vehicle> vehicles = [];
  int _actualIndex = 0; // For infinite scroll

  @override
  void initState() {
    super.initState();

    vehicles = List<Vehicle>.from(widget.extraData?['vehicle'] ?? []);

    final selectedVehicleIndex = widget.extraData?['selectedVehicleIndex'] as int? ?? 0;
    _currentVehicleIndex = selectedVehicleIndex;
    _actualIndex = selectedVehicleIndex;
    
    if (_currentVehicleIndex < 0) _currentVehicleIndex = 0;
    if (_actualIndex < 0) _actualIndex = 0;

    // Start at a high number to enable infinite scrolling
    final initialPage = vehicles.isEmpty ? 0 : (10000 + _currentVehicleIndex);
    _pageController = PageController(initialPage: initialPage);
  }

 

  void _onPreviousVehicle() {
    if (vehicles.isNotEmpty) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onNextVehicle() {
    if (vehicles.isNotEmpty) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  String _formatAmount(dynamic amount) {
    if (amount == null) return '\$0.00';
    return '\$${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = vehicles.isEmpty ? null : vehicles[_actualIndex];
    final fareBreakdown = vehicle?.fareBreakdown ?? {};

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: Stack(
        children: [
          // Background map
          SizedBox(
            height: MediaQuery.of(context).size.height,
            width: double.infinity,
            child: NbMapWidget(
              apiKey: AppConstants.nextBillionKey,
              // showControls: true,
              fitToRoute: true,
            ),
          ),

          // Bottom sheet card
          Align(
            alignment: Alignment.bottomCenter,
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xffF1F1F1),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Vehicle Carousel Card
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 30),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 70),
                            child: SizedBox(
                              height: 50,
                              child: vehicles.isEmpty
                                  ? const Center(child: Text('No vehicles available'))
                                  : PageView.builder(
                                      controller: _pageController,
                                      itemCount: null, // Infinite items
                                      onPageChanged: (index) {
                                        setState(() {
                                          _actualIndex = index % vehicles.length;
                                          _currentVehicleIndex = _actualIndex;
                                         
                                        });
                                      },
                                      itemBuilder: (context, index) {
                                        final actualIndex = index % vehicles.length;
                                        final vehicle = vehicles[actualIndex];
                                        return Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  "${vehicle.vehicleType}   |   ",
                                                  style: const TextStyle(
                                                    fontFamily: 'SF UI Display',
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 20,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                                SvgPicture.asset(
                                                  'assets/svg/forMe.svg',
                                                  width: 10,
                                                  height: 10,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  "${vehicle.maxPassengers}",
                                                  style: const TextStyle(
                                                    fontFamily: 'SF UI Display',
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 20,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              vehicle.vehicleDesc.isEmpty
                                                  ? 'Everyday simple rides'
                                                  : vehicle.vehicleDesc,
                                              style: AppStyles.bodyText2,
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                            ),
                          ),

                          // Vehicle image
                          Positioned(
                            top: -60,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: vehicle != null ? Image.asset(
                                VehicleAssets.getAsset(vehicle.vehicleType),
                                height: 150,
                                fit: BoxFit.contain,
                              ) : Container(),
                            ),
                          ),

                          // Left arrow
                          Positioned(
                            top: 37,
                            left: -25,
                            child: GestureDetector(
                              onTap: _onPreviousVehicle,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: GestureDetector(
                                  onTap: _onPreviousVehicle,
                                  child: Icon(
                                    Icons.chevron_left,
                                    size: 22,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Right arrow
                          Positioned(
                            top: 37,
                            right: -25,
                            child: GestureDetector(
                              onTap: _onNextVehicle,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: GestureDetector(
                                  onTap: _onNextVehicle,
                                  child: Icon(
                                    Icons.chevron_right,
                                    size: 22,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Fare Breakdown Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Fare", style: AppStyles.bodyText1.copyWith(fontWeight: FontWeight.w700)),
                              Text(_formatAmount(fareBreakdown['summary']?['totalFare']),
                                  style: AppStyles.bodyText1.copyWith(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          CustomPaint(
                            painter: _DashedLinePainter(),
                            child: const SizedBox(height: 1, width: double.infinity),
                          ),
                          const SizedBox(height: 12),

                          if (fareBreakdown.isNotEmpty) ...[
                            _FareRow(label: 'Fare', amount: fareBreakdown['baseCharges']?['baseFare']),
                            _FareRow(label: 'Estimated Tolls', amount: fareBreakdown['usageCharges']?['tollCharges']),
                            _FareRow(label: 'Platform Fee', amount: fareBreakdown['platformFees']?['bookingFee']),
                            _FareRow(label: 'Govt Levy', amount: fareBreakdown['taxes']?['govtLevy']),
                            _FareRow(label: 'Fuel Surcharge', amount: fareBreakdown['usageCharges']?['fuelSurcharge']),
                            _FareRow(label: 'Trip Handling Fee', amount: fareBreakdown['platformFees']?['handlingFee']),
                            if (fareBreakdown['taxes']?['gstAmount'] != null &&
                                fareBreakdown['taxes']?['gstAmount'] > 0)
                              _FareRow(label: 'GST', amount: fareBreakdown['taxes']?['gstAmount']),
                          ],

                          const Divider(height: 24, color: Colors.grey),

                          GestureDetector(
                            onTap: () {
                              if (vehicle != null) {
                                context.push(
                                  AppRoutes.fareBreakUpScreen.withLeadingSlash(),
                                  extra: {
                                    'vehicle': vehicle,
                                    'fareBreakdown': fareBreakdown,
                                  },
                                );
                              }
                            },
                            child: Row(
                              children: [
                                Text(
                                  "Learn more about your fare",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                SvgPicture.asset('assets/svg/fareinfo.svg', width: 20, height: 20),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Done Button
                    SafeArea(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                          context.pop();
                          },
                          style: AppStyles.primaryButton,
                          child: const Text("Done"),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 5.0;
    const dashSpace = 3.0;
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 1;

    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
