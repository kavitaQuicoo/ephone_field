import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';

class FareInfoScreen extends StatelessWidget {
  const FareInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fareDetails = [
      {"label": "Fare", "value": "\$22.00"},
      {"label": "Estimated Tolls", "value": "\$3.31"},
      {"label": "Platform Fee", "value": "\$0.55"},
      {"label": "Govt Levy", "value": "\$1.32"},
      {"label": "Fuel Surcharge", "value": "\$0.25"},
      {"label": "Trip Handling Fee", "value": "\$0.41"},
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: Stack(
        children: [
          // Map background (placeholder)
          Positioned.fill(
            child: Image.asset(
              "assets/bookRide/Basemap.png",
              fit: BoxFit.cover,
            ),
          ),

          // Slip-style Card
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 60),
                  Container(
                    margin: EdgeInsets.only(bottom: 20),
                    child: DottedBorder(
                      options: RectDottedBorderOptions(
                        color: Colors.grey.shade400,
                        strokeWidth: 1,
                        dashPattern: const [4, 3],
                        borderPadding: EdgeInsets.zero,
                        padding: EdgeInsets.zero,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            left: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                            right: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                            top: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none, // allow image to overflow
                          children: [
                            // 🔹 Content below image
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: const [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: Colors.white,
                                        child: Icon(
                                          Icons.chevron_left,
                                          size: 20,
                                          color: Colors.black,
                                        ),
                                      ),
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: Colors.white,
                                        child: Icon(
                                          Icons.chevron_right,
                                          size: 20,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const Text(
                                    "Q-Comfort   |   👤4",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    "Everyday simple rides",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // 🔹 Car image overlapping top border
                            Positioned(
                              top: -120, // half outside border
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Image.asset(
                                  "assets/images/sedan.png",
                                  height: 200,
                                  width: 200,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 🔹 Fare Breakdown Card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        // Top Fare Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text(
                              "Fare",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "\$27.91",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),

                        // Breakdown items
                        for (var item in fareDetails)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(item["label"]!),
                                Text(
                                  item["value"]!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const Divider(height: 24),

                        // Learn More
                        Row(
                          children: [
                            Text(
                              "Learn more about your fare",
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 14,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            SizedBox(width: 4),
                            GestureDetector(
                              onTap: () => context.push(
                                AppRoutes.fareBreakUpScreen.withLeadingSlash(),
                              ),
                              child: Icon(
                                Icons.open_in_new,
                                size: 16,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🔹 Done Button
                  SafeArea(
                    child: ElevatedButton(
                      onPressed: () => context.push(
                        AppRoutes.paymentOptionsScreen.withLeadingSlash(),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Done",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.limeAccent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
