import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_estimate_provider.dart';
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
  final bool isBold;

  const _FareRow({
    Key? key,
    required this.label,
    required this.amount,
    this.isBold = false,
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
            style: TextStyle(
              fontFamily:
                  "SF UI Display", // 👈 make sure font added in pubspec.yaml
              fontWeight: FontWeight.w500, // 👈 500 = medium
              fontSize: 14,

              letterSpacing: 0, // 👈 letter-spacing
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

  @override
  void initState() {
    super.initState();
    final List<Vehicle> vehiclesList = widget.extraData?['vehicle'];

    vehicles = vehiclesList;

    final selectedVehicle = widget.extraData?['selectedVehicle'];
    _currentVehicleIndex = selectedVehicle != null
        ? vehicles.indexOf(selectedVehicle)
        : 0;
    if (_currentVehicleIndex < 0) _currentVehicleIndex = 0;

    _pageController = PageController(initialPage: _currentVehicleIndex);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateFareEstimate();
    });
  }

  void _updateFareEstimate() {
    if (widget.extraData?['request'] != null && vehicles.isNotEmpty) {
      final request = Map<String, dynamic>.from(widget.extraData!['request']);
      request['vehicleGuid'] = vehicles[_currentVehicleIndex].vehicleGuid;
      ref.read(rideEstimateProvider.notifier).getFareEstimate(request);
    }
  }

  String _getVehicleAsset(String type) {
    switch (type.toLowerCase()) {
      case 'q-comfort':
        return 'assets/images/q_comfort.png';
      case 'q-xl':
        return 'assets/images/q_xl.png';
      case 'q-lux':
        return 'assets/images/q_lux.png';
      case 'q-bussiness':
        return 'assets/images/bussiness.png';
      default:
        return 'assets/images/q_comfort.png';
    }
  }

  void _onPreviousVehicle() {
    if (_currentVehicleIndex > 0) {
      final newIndex = _currentVehicleIndex - 1;
      setState(() {
        _currentVehicleIndex = newIndex;
      });
      _pageController.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _updateFareEstimate(); // <-- call API and update data
    }
  }

  void _onNextVehicle() {
    if (_currentVehicleIndex < vehicles.length - 1) {
      final newIndex = _currentVehicleIndex + 1;
      setState(() {
        _currentVehicleIndex = newIndex;
      });
      _pageController.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _updateFareEstimate(); // <-- call API and update data
    }
  }

  String _formatAmount(dynamic amount) {
    if (amount == null) return '\$0.00';
    return '\$${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final fareEstimateState = ref.watch(rideEstimateProvider);

    if (fareEstimateState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (fareEstimateState.error != null) {
      return Scaffold(body: Center(child: Text(fareEstimateState.error!)));
    }

    final fareBreakdown = fareEstimateState.data?['fareBreakdown'];
    final vehicleType = fareEstimateState.data?['vehicleType'];
    final distance = fareEstimateState.data?['distance'];

    final estimatedDuration = fareEstimateState.data?['estimatedDuration'];

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: Stack(
        children: [
          // 🔹 Background map
          Positioned.fill(
            child: NbMapWidget(
              apiKey: AppConstants.nextBillionKey,
              // onLocationPicked: (latlng) {},
            ),
          ),

          // 🔹 Bottom Sheet Card
          Align(
            alignment: Alignment.bottomCenter,
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 35,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffF1F1F1),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 50,
                                  child: vehicles.isEmpty
                                      ? const Center(
                                          child: Text('No vehicles available'),
                                        )
                                      : PageView.builder(
                                          controller: _pageController,
                                          itemCount: vehicles.length,
                                          onPageChanged: (index) {
                                            if (index >= 0 &&
                                                index < vehicles.length) {
                                              setState(() {
                                                _currentVehicleIndex = index;
                                                ref
                                                    .read(
                                                      selectedVehicleProvider
                                                          .notifier,
                                                    )
                                                    .setVehicle(
                                                      vehicles[index],
                                                    );
                                                _updateFareEstimate();
                                              });
                                            }
                                          },
                                          itemBuilder: (context, index) {
                                            if (index >= vehicles.length)
                                              return const SizedBox();
                                            final vehicle = vehicles[index];
                                            return Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                // Inside your widget:
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      "$vehicleType   |   ",
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'SF UI Display',
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontStyle:
                                                            FontStyle.normal,
                                                        fontSize: 20,
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                                    SvgPicture.asset(
                                                      'assets/svg/forMe.svg', // Path to your custom SVG
                                                      width: 10,
                                                      height:
                                                          10, // Adjust size as needed
                                                    ),
                                                    SizedBox(
                                                      width: 4,
                                                    ), // small spacing between icon and number
                                                    Text(
                                                      "${vehicle.maxPassengers}",
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'SF UI Display',
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontStyle:
                                                            FontStyle.normal,
                                                        fontSize: 20,
                                                        height: 1.4,
                                                        letterSpacing: 0,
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

                                // 🔹 Dashed line only at bottom
                              ],
                            ),
                          ),

                          // 🔹 Vehicle Image
                          Positioned(
                            top: -60,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Image.asset(
                                _getVehicleAsset(
                                  vehicles[_currentVehicleIndex].vehicleType,
                                ),
                                height: 150,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),

                          // 🔹 Left Arrow
                          Positioned(
                            top: 37,
                            left: -25,
                            child: GestureDetector(
                              onTap: () {
                                if (_currentVehicleIndex > 0) {
                                  _onPreviousVehicle();
                                }
                              },
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.chevron_left,
                                  size: 22,
                                  color: _currentVehicleIndex > 0
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                            ),
                          ),

                          // 🔹 Right Arrow
                          Positioned(
                            top: 37,
                            right: -25,
                            child: GestureDetector(
                              onTap: () {
                                if (_currentVehicleIndex <
                                    vehicles.length - 1) {
                                  _onNextVehicle();
                                }
                              },
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.chevron_right,
                                  size: 22,
                                  color:
                                      _currentVehicleIndex < vehicles.length - 1
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: CustomPaint(
                        painter: _DashedLinePainter(),
                        child: SizedBox(height: 1, width: double.infinity),
                      ),
                    ),
                    // 🔹 Fare Breakdown Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          // Total fare
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Fare",
                                style: AppStyles.bodyText1.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                _formatAmount(
                                  fareBreakdown?['summary']?['totalFare'],
                                ),
                                style: AppStyles.bodyText1.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          CustomPaint(
                            painter: _DashedLinePainter(),
                            child: SizedBox(height: 1, width: double.infinity),
                          ),
                          const SizedBox(height: 12),

                          // Show only API fields
                          if (fareBreakdown != null) ...[
                            _FareRow(
                              label: 'Fare',
                              amount: fareBreakdown['baseCharges']?['baseFare'],
                            ),
                            _FareRow(
                              label: 'Estimated Tolls',
                              amount:
                                  fareBreakdown['usageCharges']?['tollCharges'],
                            ),
                            _FareRow(
                              label: 'Platform Fee',
                              amount:
                                  fareBreakdown['platformFees']?['bookingFee'],
                            ),
                            _FareRow(
                              label: 'Govt Levy',
                              amount: fareBreakdown['taxes']?['govtLevy'],
                            ),
                            _FareRow(
                              label: 'Fuel Surcharge',
                              amount:
                                  fareBreakdown['usageCharges']?['fuelSurcharge'],
                            ),
                            _FareRow(
                              label: 'Trip Handling Fee',
                              amount:
                                  fareBreakdown['platformFees']?['handlingFee'],
                            ),
                            // GST only if present and > 0
                            if (fareBreakdown['taxes']?['gstAmount'] != null &&
                                fareBreakdown['taxes']?['gstAmount'] > 0)
                              _FareRow(
                                label: 'GST',
                                amount: fareBreakdown['taxes']?['gstAmount'],
                              ),
                          ],

                          Divider(color: Colors.grey.shade300, height: 24),

                          // Learn more link
                          GestureDetector(
                            onTap: () {
                              final fareEstimateState = ref.read(
                                rideEstimateProvider,
                              );
                              if (fareEstimateState.data != null) {
                                context.push(
                                  AppRoutes.fareBreakUpScreen
                                      .withLeadingSlash(),
                                  extra: {
                                    'vehicle': vehicles[_currentVehicleIndex],
                                    'fareBreakdown': fareEstimateState
                                        .data?['fareBreakdown'],
                                  },
                                );
                              }
                            },
                            child: Row(
                              children: [
                                Text(
                                  "Learn more about your fare",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                SizedBox(width: 6),

                                SvgPicture.asset(
                                  'assets/svg/fareinfo.svg', // Path to your custom SVG
                                  width: 20, // Adjust size as needed
                                  height: 20,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 🔹 Done Button
                    SafeArea(
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final updatedVehicle = Vehicle(
                              vehicleGuid:
                                  vehicles[_currentVehicleIndex].vehicleGuid ??
                                  '',
                              vehicleType:
                                  vehicles[_currentVehicleIndex].vehicleType ??
                                  '',
                              vehicleDesc:
                                  '${fareEstimateState.data?['estimatedDuration'] ?? ''}',
                              maxPassengers:
                                  vehicles[_currentVehicleIndex].maxPassengers,
                              baseFare:
                                  fareBreakdown['baseCharges']?['baseFare'] ??
                                  0.0,
                              driversCount: 1,
                              estimatedFare:
                                  fareBreakdown?['summary']?['totalFare'] ??
                                  0.0,
                            );

                            // Update state
                            ref
                                .read(selectedVehicleProvider.notifier)
                                .setVehicle(updatedVehicle);

                            ref
                                .read(selectedEstimateGuidProvider.notifier)
                                .setEstimateGuid(
                                  fareEstimateState.data?['estimateGuid'] ?? '',
                                );
                            context.push(
                              AppRoutes.rideConfirmScreen.withLeadingSlash(),
                            );
                          },
                          style: AppStyles.primaryButton,

                          child: Text("Done"),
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

  /// 🔹 Reusable Nav Arrow
  Widget _navArrow({
    required VoidCallback onTap,
    required bool enabled,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: CircleAvatar(
        radius: 18,
        backgroundColor: Colors.white,
        child: Icon(
          icon,
          size: 22,
          color: enabled ? Colors.black : Colors.grey,
        ),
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
