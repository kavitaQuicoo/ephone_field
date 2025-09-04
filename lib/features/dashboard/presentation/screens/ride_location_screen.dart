import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/widgets/location_inputfield.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/widgets/toggle_actionbtn.dart';

class RideLocationScreen extends StatefulWidget {
  const RideLocationScreen({super.key});

  @override
  State<RideLocationScreen> createState() => _RideLocationScreenState();
}

class _RideLocationScreenState extends State<RideLocationScreen> {
  String selected = "Ride Now";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// --- Map Background ---
          Positioned.fill(
            child: Image.asset(
              "assets/bookRide/Basemap.png",
              fit: BoxFit.cover,
            ),
          ),

          /// --- Back Button ---
          Positioned(
            top: 16,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          /// --- Bottom Sheet ---
          DraggableScrollableSheet(
            initialChildSize: 0.4, // half open initially
            minChildSize: 0.2, // can be dragged down to this
            maxChildSize: 0.85, // max height
            builder: (context, scrollController) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        "Book a Ride",
                        style: TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w600,
                          fontSize: 23,
                          height: 1.4,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Select Your Destination",
                        style: TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          height: 1.4,
                          color: Color(0xFF6A6A6A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          OptionButton(
                            icon: Icons.directions_car,
                            label: "Ride Now",
                            isSelected: true,
                            arrowDirection: OptionArrowDirection.down, // ▼
                            onPressed: () {},
                          ),
                          const SizedBox(width: 12),
                          OptionButton(
                            icon: Icons.person,
                            label: "For Me",
                            arrowDirection: OptionArrowDirection.down, // ▶
                            onPressed: () {},
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      LocationTextField(
                        hintText: "Where to?",
                        prefixIcon: Icons.search,
                        readOnly: true,
                        onTap: () => context.push(
                          AppRoutes.rideBookScreen.withLeadingSlash(),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? "Please enter destination"
                            : null,
                        controller: null,
                      ),

                      const SizedBox(height: 16),

                      _buildPromoBanner("assets/bookRide/banner1.png"),
                      const SizedBox(height: 20),

                      _buildPromoBanner("assets/bookRide/banner2.png"),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Promo Banner Widget
  Widget _buildPromoBanner(String imagePath) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(width: double.infinity, imagePath, fit: BoxFit.cover),
    );
  }
}
