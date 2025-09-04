import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/screens/add_addrees_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/widgets/location_inputfield.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/widgets/toggle_actionbtn.dart';

class AddStopsScreen extends StatefulWidget {
  const AddStopsScreen({super.key});

  @override
  State<AddStopsScreen> createState() => _AddStopsScreenState();
}

class _AddStopsScreenState extends State<AddStopsScreen> {
  final List<TextEditingController> stopControllers = [
    TextEditingController(text: ""), // Pickup (empty by default)
  ];

  void _addStop() {
    // Max 5 limit (Pickup + Stops + Destination)
    if (stopControllers.length >= 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can add max 5 stops only")),
      );
      return;
    }

    setState(() {
      stopControllers.add(TextEditingController(text: ""));
    });
  }

  void _removeStop(int index) {
    // Prevent removing pickup (first) and destination (last)
    if (index == 0) return;

    setState(() {
      stopControllers.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🔹 Map full screen
          Positioned.fill(
            child: Image.asset(
              "assets/bookRide/Basemap.png",
              fit: BoxFit.cover,
            ),
          ),

          // 🔹 Top-attached Bottom Sheet (actually white container)
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30), // 👈 top se chipka hua

                  top: Radius.circular(0), // 👈 top se chipka hua
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    // padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      // Header
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.black,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Expanded(
                            child: Text(
                              "Add Stops",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: "SF UI Display",
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Option Buttons
                      Row(
                        children: [
                          OptionButton(
                            icon: Icons.directions_car,
                            label: "Ride Now",
                            isSelected: true,
                            arrowDirection: OptionArrowDirection.down,
                            onPressed: () {},
                          ),
                          const SizedBox(width: 12),
                          OptionButton(
                            icon: Icons.person,
                            label: "For Me",
                            arrowDirection: OptionArrowDirection.down,
                            onPressed: () {},
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Stops list
                      for (int i = 0; i < stopControllers.length; i++)
                        _StopTile(
                          controller: stopControllers[i],
                          hintText: i == 0
                              ? "Pickup Location"
                              : (i == stopControllers.length - 1
                                    ? "Destination"
                                    : "Stop $i"),
                          color: i == 0
                              ? Colors.green
                              : (i == stopControllers.length - 1
                                    ? Colors.red
                                    : Colors.orange),
                          number: (i != 0 && i != stopControllers.length - 1)
                              ? "$i"
                              : null,
                          showLine: i != stopControllers.length - 1,
                          onRemove: () => _removeStop(i),
                        ),

                      if (stopControllers.length < 6)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _addStop,
                            icon: const Icon(
                              Icons.add_circle,
                              color: Colors.green,
                            ),
                            label: const Text(
                              "Add Stops",
                              style: TextStyle(
                                fontFamily: "SF UI Display",
                                fontWeight: FontWeight.w500,
                                fontSize: 15,
                                color: Color(0xFF212121),
                              ),
                            ),
                          ),
                        ),

                      // Notice Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Please keep stops to 3 minutes or less",
                              style: TextStyle(
                                fontFamily: "SF UI Display",
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              "As a courtesy to your driver and their time, please limit each stop to 3 minutes or less. Otherwise, your fare may change.",
                              style: TextStyle(
                                fontFamily: "SF UI Display",
                                fontWeight: FontWeight.w400,
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // 🔹 Bottom Continue Button
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: () =>
                context.push(AppRoutes.chooseRideScreen.withLeadingSlash()),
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
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.limeAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StopTile extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Color color;
  final String? number;
  final bool showLine;
  final VoidCallback onRemove;

  const _StopTile({
    super.key,
    required this.controller,
    required this.hintText,
    required this.color,
    required this.onRemove,
    this.number,
    this.showLine = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (showLine)
          Positioned(
            left: 19,
            top: 20,
            bottom: 0,
            child: Container(width: 2, color: Colors.grey.shade400),
          ),

        Row(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    // 🔹 Circle indicator
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                      ),
                      alignment: Alignment.center,
                      child: number != null
                          ? Text(
                              number!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),

                    // 🔹 Read-only input → open AddAddressScreen on tap
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        readOnly: true,
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddAddressScreen(),
                            ),
                          );
                          if (result != null && result is String) {
                            controller.text = result;
                          }
                        },
                        style: const TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          height: 1.0, // line-height: 100%
                          letterSpacing: 0.0,
                          color: Colors.black, // text color white on dark bg
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: hintText,
                          hintStyle: const TextStyle(
                            fontFamily: "SF UI Display",
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            height: 1.0,
                            letterSpacing: 0.0,
                            color: Colors.grey, // hint grey
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),

                    const Icon(
                      Icons.drag_handle,
                      color: Colors.black54,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),

            GestureDetector(
              onTap: onRemove,
              child: const Icon(Icons.close, color: Colors.black45, size: 20),
            ),
          ],
        ),
      ],
    );
  }
}
