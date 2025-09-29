import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle.dart';
import 'package:quicoo_driver_app/core/constants/figma_sizer.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/choose_ride_screen.dart';

class FareBreakupScreen extends ConsumerWidget {
  final Map<String, dynamic>? extraData;

  const FareBreakupScreen({super.key, this.extraData});

  String _formatAmount(dynamic amount) {
    if (amount == null) return '\$0.00';
    return '\$${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Vehicle? vehicle = extraData?['vehicle'];
    final fareBreakdown = extraData?['fareBreakdown'];

    if (fareBreakdown == null) {
      return const Scaffold(
        body: Center(child: Text('No fare breakdown data available')),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 🔹 Header Row
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: FigmaSizer.w(16),
                vertical: FigmaSizer.h(8),
              ),
              child: Row(
                children: [
                  const Spacer(),
                  Text(
                    "Fare Breakup",
                    textAlign: TextAlign.center,
                    style: AppStyles.titleLarge,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.black),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: FigmaSizer.w(16)),
                children: <Widget>[
                  SizedBox(height: FigmaSizer.h(8)),

                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child: Image.asset(
                          _getVehicleAsset(vehicle!.vehicleType),
                          height: 150,
                          fit: BoxFit.contain,
                        ),
                      ),
                      // Inside your widget:
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "${vehicle!.vehicleType}   |   ",
                            style: TextStyle(
                              fontFamily: 'SF UI Display',
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.normal,
                              fontSize: 20,
                              color: Colors.black,
                            ),
                          ),
                          SvgPicture.asset(
                            'assets/svg/forMe.svg', // Path to your custom SVG
                            width: 10,
                            height: 10, // Adjust size as needed
                          ),
                          SizedBox(
                            width: 4,
                          ), // small spacing between icon and number
                          Text(
                            "${vehicle!.maxPassengers}",
                            style: TextStyle(
                              fontFamily: 'SF UI Display',
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.normal,
                              fontSize: 20,
                              height: 1.4,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),

                      Text(
                        vehicle!.vehicleDesc.isEmpty
                            ? 'Everyday simple rides'
                            : vehicle.vehicleDesc,
                        style: AppStyles.bodyText2,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 🔹 Base fare details (only as per Figma image)
                  _fareRow(
                    "Fare",
                    _formatAmount(fareBreakdown?['baseCharges']?['baseFare']),
                  ),
                  _fareRow(
                    "Time Rate",
                    fareBreakdown?['fareRules']?['timeRatePerMin'] != null
                        ? "\$${fareBreakdown?['fareRules']?['timeRatePerMin'].toStringAsFixed(2)}/ min"
                        : "--",
                  ),
                  _fareRow(
                    "Minimum Fare",
                    _formatAmount(fareBreakdown?['baseCharges']?['minFare']),
                  ),
                  _fareRow(
                    "Service Fee",
                    _formatAmount(
                      fareBreakdown?['platformFees']?['serviceFee'],
                    ),
                  ),
                  _fareRow(
                    "Government Transport Levy",
                    _formatAmount(fareBreakdown?['taxes']?['govtLevy']),
                  ),
                  _fareRow(
                    "Fuel Surcharge",
                    fareBreakdown?['fareRules']?['fuelRatePerKm'] != null
                        ? "\$${fareBreakdown?['fareRules']?['fuelRatePerKm'].toStringAsFixed(2)}/ km"
                        : "--",
                  ),
                  _fareRow(
                    "Distance Rate",
                    fareBreakdown?['usageCharges']?['distanceRate'] != null
                        ? "\$${fareBreakdown?['usageCharges']?['distanceRate'].toStringAsFixed(2)}/ km"
                        : "--",
                  ),
                  SizedBox(height: FigmaSizer.h(8)),

                  // 🔹 Distance Rate Table (from slabs, as per image)
                  if (fareBreakdown?['distanceRateSlabs'] != null)
                    _tableRow(
                      fareBreakdown['distanceRateSlabs']
                          .map<String>((slab) => slab['range'] as String)
                          .toList(),
                      fareBreakdown['distanceRateSlabs']
                          .map<String>(
                            (slab) => "\$${slab['rate'].toString()}/km",
                          )
                          .toList(),
                    ),

                  SizedBox(height: FigmaSizer.h(16)),

                  // 🔹 Waiting Fee (as per image)
                  _fareRow("Waiting fee", "nil"),

                  const SizedBox(height: 8),

                  // Waiting fee table (from fareRules, as per image)
                  if (fareBreakdown?['fareRules'] != null)
                    _tableRow(
                      [
                        "wait < ${fareBreakdown['fareRules']['waitingFreeMins']} min",
                        "wait > ${fareBreakdown['fareRules']['waitingFreeMins']} min",
                        "Max wait fee",
                      ],
                      [
                        "nil",
                        "\$${fareBreakdown['fareRules']['waitingRatePerMin']}/ min",
                        "\$${fareBreakdown['fareRules']['maxWaitingFee']}",
                      ],
                    ),

                  const SizedBox(height: 20),

                  // 🔹 Notes
                  _sectionText(
                    "Changes",
                    "Before your ride begins, you’ll see an estimated fare calculated from the expected distance and duration. "
                        "Your final fare may adjust if tolls are incurred, stops are added, the route changes, or if unexpected delays like traffic occur.",
                  ),
                  _sectionText(
                    "Dynamic Pricing",
                    "Adjustments based on demand conditions. Example: Up to 10% increase during peak hours",
                  ),
                  _sectionText(
                    "Handling Fee",
                    "A 1.5% handling fee applies to all Quicoo rides. The handling fee is included and shown in the estimated fare.",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Fare row widget
  Widget _fareRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'SF UI Display', // Font family
              fontWeight: FontWeight.w500, // Weight 500
              fontStyle:
                  FontStyle.normal, // Medium in CSS maps to normal in Flutter
              fontSize: 14, // Font size
              height: 1.0, // Line-height 100%
              letterSpacing: 0, // Letter spacing
              color: Color(0xFF4D4D4D), // Hex color #4d4d4d
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'SF UI Display', // Font family
              fontWeight: FontWeight.w500, // Weight 500
              fontStyle:
                  FontStyle.normal, // Medium in CSS maps to normal in Flutter
              fontSize: 14, // Font size
              height: 1.0, // Line-height 100%
              letterSpacing: 0, // Letter spacing
              color: Color(0xFF4D4D4D), // Hex color #4d4d4d
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Table widget
  Widget _tableRow(List<String> headers, List<String> values) {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade400, width: 1),
      children: [
        TableRow(
          children: headers
              .map(
                (h) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: Text(
                      h,
                      style: TextStyle(
                        fontFamily: "SF Pro Display",
                        fontSize: FigmaSizer.w(14),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        TableRow(
          children: values
              .map(
                (v) => Padding(
                  padding: EdgeInsets.all(FigmaSizer.w(8)),
                  child: Center(
                    child: Text(
                      v,
                      style: TextStyle(
                        fontFamily: "SF Pro Display",
                        fontSize: FigmaSizer.w(14),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  // 🔹 Section with title + description
  Widget _sectionText(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'SF UI Display', // Font family
              fontWeight: FontWeight.w500, // Weight 500
              fontStyle:
                  FontStyle.normal, // Medium in CSS maps to normal in Flutter
              fontSize: 14, // Font size
              height: 1.0, // Line-height 100%
              letterSpacing: 0, // Letter spacing
              color: Color(0xFF212121), // Hex color #4d4d4d
            ),
          ),
          SizedBox(height: FigmaSizer.h(4)),
          Text(
            desc,
            style: TextStyle(
              fontFamily: 'SF UI Display', // Font family
              fontWeight: FontWeight.w500, // Weight 500
              fontStyle:
                  FontStyle.normal, // Medium in CSS maps to normal in Flutter
              fontSize: 14, // Font size
              height: 1.0, // Line-height 100%
              letterSpacing: 0, // Letter spacing
              color: Color(0xFF6A6A6A), // Hex color #4d4d4d
            ),
          ),
        ],
      ),
    );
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
