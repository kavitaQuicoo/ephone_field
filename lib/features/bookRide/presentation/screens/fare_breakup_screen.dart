import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle.dart';
import 'package:quicoo_driver_app/core/constants/figma_sizer.dart';

class FareBreakupScreen extends ConsumerWidget {
  final Map<String, dynamic>? extraData;

  const FareBreakupScreen({super.key, this.extraData});

  String _getVehicleAsset(String type) {
    switch (type.toLowerCase()) {
      case 'q-comfort':
        return 'assets/images/q_comfort.png';
      case 'q-xl':
        return 'assets/images/q_xl.png';
      case 'q-lux':
        return 'assets/images/q_lux.png';
      default:
        return 'assets/images/q_comfort.png';
    }
  }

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

                  // 🔹 Car + Title
                  Column(
                    children: [
                      Image.asset(
                        _getVehicleAsset(vehicle?.vehicleType ?? 'q-comfort'),
                        height: FigmaSizer.h(80),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${vehicle?.vehicleType ?? 'Q-Comfort'}   |   👤${vehicle?.maxPassengers ?? 4}",
                        style: TextStyle(
                          fontFamily: "SF Pro Display",
                          fontWeight: FontWeight.w600,
                          fontSize: FigmaSizer.w(16),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 🔹 Base fare details
                  _fareRow(
                    "Base Fare",
                    _formatAmount(fareBreakdown?['baseCharges']?['baseFare']),
                  ),
                  _fareRow(
                    "Time Rate",
                    "\$${fareBreakdown?['usageCharges']?['timeRate']?.toStringAsFixed(2) ?? '0.00'}/min",
                  ),
                  _fareRow(
                    "Distance Rate",
                    "\$${fareBreakdown?['usageCharges']?['distanceRate']?.toStringAsFixed(2) ?? '0.00'}/km",
                  ),
                  _fareRow(
                    "Service Fee",
                    _formatAmount(
                      fareBreakdown?['platformFees']?['serviceFee'],
                    ),
                  ),
                  _fareRow(
                    "Government Levy",
                    _formatAmount(fareBreakdown?['taxes']?['govtLevy']),
                  ),
                  if (fareBreakdown?['usageCharges']?['fuelSurcharge'] != null)
                    _fareRow(
                      "Fuel Surcharge",
                      _formatAmount(
                        fareBreakdown?['usageCharges']?['fuelSurcharge'],
                      ),
                    ),

                  SizedBox(height: FigmaSizer.h(8)),

                  // 🔹 Distance Rate Table
                  _tableRow(
                    ["< 7 km:", "7 - 20 km:", "> 20 km:"],
                    ["\$0.91/km", "\$0.75/km", "\$0.65/km"],
                  ),

                  SizedBox(height: FigmaSizer.h(16)),

                  // 🔹 Waiting Fee
                  _fareRow("Waiting fee", "nil"),

                  const SizedBox(height: 8),

                  _tableRow(
                    ["wait < 5 min", "wait > 5min", "Max wait fee"],
                    ["nil", "\$0.60/ min", "\$9"],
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
              fontFamily: "SF Pro Display",
              fontSize: FigmaSizer.w(15),
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: "SF Pro Display",
              fontWeight: FontWeight.w600,
              fontSize: FigmaSizer.w(15),
              color: Colors.black,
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
              fontFamily: "SF Pro Display",
              fontWeight: FontWeight.w600,
              fontSize: FigmaSizer.w(16),
            ),
          ),
          SizedBox(height: FigmaSizer.h(4)),
          Text(
            desc,
            style: TextStyle(
              fontFamily: "SF Pro Display",
              fontSize: FigmaSizer.w(14),
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
