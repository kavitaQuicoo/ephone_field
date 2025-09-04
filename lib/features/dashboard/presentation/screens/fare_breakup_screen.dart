import 'package:flutter/material.dart';

class FareBreakupScreen extends StatelessWidget {
  const FareBreakupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 🔹 Header Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Spacer(),
                  const Text(
                    "Fare Breakup",
                    style: TextStyle(
                      fontFamily: "SF UI Display",
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.black),
                  )
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  const SizedBox(height: 8),

                  // 🔹 Car + Title
                  Column(
                    children: [
                      Image.asset("assets/images/sedan.png", height: 80),
                      const SizedBox(height: 8),
                      const Text(
                        "Q-Comfort   |   👤4",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 🔹 Fare Breakdown
                  _fareRow("Fare", "\$2.25"),
                  _fareRow("Time Rate", "\$0.37/ min"),
                  _fareRow("Minimum Fare", "\$7.40"),
                  _fareRow("Service Fee", "\$0.55"),
                  _fareRow("Government Transport Levy", "\$1.27"),
                  _fareRow("Fuel Surcharge", "\$0.03/ km"),
                  _fareRow("Distance Rate", "\$1.04/ km"),

                  const SizedBox(height: 8),

                  // 🔹 Distance Rate Table
                  _tableRow(
                    ["< 7 km:", "7 - 20 km:", "> 20 km:"],
                    ["\$0.91/km", "\$0.75/km", "\$0.65/km"],
                  ),

                  const SizedBox(height: 16),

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
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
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
                      style: const TextStyle(
                        fontSize: 14,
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
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: Text(
                      v,
                      style: const TextStyle(
                        fontSize: 14,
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
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
