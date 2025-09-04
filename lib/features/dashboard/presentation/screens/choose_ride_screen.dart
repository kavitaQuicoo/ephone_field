import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/payment_opsions_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/widgets/toggle_actionbtn.dart';

class ChooseRideScreen extends StatefulWidget {
  const ChooseRideScreen({super.key});

  @override
  State<ChooseRideScreen> createState() => _ChooseRideScreenState();
}

class _ChooseRideScreenState extends State<ChooseRideScreen> {
  int selectedIndex = -1;
  int selectedTab = 0; // 0 = Q-Rides, 1 = Q-Hire
  int hoveredIndex = -1; // 👈 yaha define karo

  final rides = [
    {
      "title": "Q-Comfort",
      "subtitle": "Everyday simple rides.",
      "price": "\$13.20",
      "info": "1 hr/15 km",
      "seats": "4",
      "asset": "assets/images/sedan.png",
    },
    {
      "title": "Q-XL",
      "subtitle": "More space, more comfort.",
      "price": "\$24.70",
      "info": "1 hr/15 km",
      "seats": "6",
      "asset": "assets/images/suv.png",
    },
    {
      "title": "Q-Lux",
      "subtitle": "Travel in style.",
      "price": "\$30.00",
      "info": "1 hr/15 km",
      "seats": "6",
      "asset": "assets/images/sedan2.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🔹 Map Background
          Positioned.fill(
            child: Image.asset(
              "assets/bookRide/Basemap.png",
              fit: BoxFit.cover,
            ),
          ),

          // 🔹 Draggable Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.65, // default 65% height
            minChildSize: 0.45, // minimum collapse height
            maxChildSize: 0.95, // maximum expand height
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    // Drag handle
                    Container(
                      width: 40,
                      height: 5,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    // 🔹 Scrollable content
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          const Center(
                            child: Text(
                              "Choose your Ride",
                              style: TextStyle(
                                fontFamily: "SF UI Display",
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 🔹 Tabs
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 50),
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Stack(
                              children: [
                                AnimatedAlign(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  alignment: selectedTab == 0
                                      ? Alignment.centerLeft
                                      : Alignment.centerRight,
                                  child: Container(
                                    width:
                                        MediaQuery.of(context).size.width / 2 -
                                        60,
                                    margin: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () =>
                                            setState(() => selectedTab = 0),
                                        child: Center(
                                          child: Text(
                                            "Q-Rides",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              color: selectedTab == 0
                                                  ? Colors.white
                                                  : Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () =>
                                            setState(() => selectedTab = 1),
                                        child: Center(
                                          child: Text(
                                            "Q-Hire",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              color: selectedTab == 1
                                                  ? Colors.white
                                                  : Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          for (int i = 0; i < rides.length; i++)
                            GestureDetector(
                              onTap: () => setState(() => selectedIndex = i),
                              child: MouseRegion(
                                onEnter: (_) =>
                                    setState(() => hoveredIndex = i),
                                onExit: (_) =>
                                    setState(() => hoveredIndex = -1),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeInOut,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 4,
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: selectedIndex == i
                                          ? Colors.black
                                          : Colors.grey.shade200,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                    boxShadow: [
                                      if (hoveredIndex == i ||
                                          selectedIndex == i)
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 10,
                                          spreadRadius: 2,
                                          offset: const Offset(0, 4),
                                        ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        rides[i]["asset"]!,
                                        height: 60,
                                        width: 80,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  rides[i]["title"]!,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                const Icon(
                                                  Icons.person,
                                                  size: 16,
                                                  color: Colors.black54,
                                                ),
                                                Text(
                                                  rides[i]["seats"]!,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              rides[i]["subtitle"]!,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            rides[i]["price"]!,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            rides[i]["info"]!,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.info_outline,
                                        size: 18,
                                        color: Colors.black45,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // 🔹 Bottom Row + Continue Button with Shadow & BorderRadius
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24), // top corners rounded
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, -4), // shadow upwards
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 🔹 Divider line (inside rounded corners)
                          Container(height: 1, color: Colors.grey.shade300),
                          SizedBox(height: 20),
                          // 🔹 Bottom Row
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                OptionButton(
                                  icon: Icons.person,
                                  label: "Personal",
                                  arrowDirection: OptionArrowDirection.down,
                                  onPressed: () {
                                    // Add your desired functionality here
                                  },
                                ),
                                const SizedBox(width: 8),
                                OptionButton(
                                  icon: Icons.credit_card,
                                  label: "....9876",
                                  arrowDirection: OptionArrowDirection.down,
                                  onPressed: () {
                                     Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            PaymentOptionsScreen(),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 8),
                                OptionButton(
                                  icon: Icons.access_time,
                                  label: "Ride Now",
                                  arrowDirection: OptionArrowDirection.down,
                                  onPressed: () {
                                    // Navigate back to PaymentOptionsScreen
                                  
                                  },
                                ),
                              ],
                            ),
                          ),

                          // 🔹 Continue Button
                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: ElevatedButton(
                                onPressed: () => context.push(
                                  AppRoutes.fareInfoScreen.withLeadingSlash(),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  minimumSize: const Size(double.infinity, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  "Continue",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                    color: Colors.limeAccent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // 🔹 Chip widget
  Widget _bottomChip(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: Colors.black),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
