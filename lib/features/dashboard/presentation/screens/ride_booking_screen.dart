import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';

import 'package:quicoo_driver_app/features/dashboard/presentation/widgets/location_inputfield.dart';
import 'package:quicoo_driver_app/features/dashboard/presentation/widgets/toggle_actionbtn.dart';

class RideBookingScreen extends StatefulWidget {
  const RideBookingScreen({super.key});

  @override
  State<RideBookingScreen> createState() => _RideBookingScreenState();
}

class _RideBookingScreenState extends State<RideBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();
  String selected = "Ride Now";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ✅ Map background
          Positioned.fill(
            child: Image.asset(
              "assets/bookRide/Basemap.png",
              fit: BoxFit.cover,
            ),
          ),

          // ✅ Always-open Draggable Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.9, // Default open (25% height)
            minChildSize: 0.2, // Minimum height
            maxChildSize: 0.95, // Maximum expand
            expand: true,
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
                child: Form(
                  key: _formKey,
                  child: ListView(
                    controller: scrollController,
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 5,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      // Header with Back Arrow + Title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.black,
                            ),
                            onPressed: () =>
                                Navigator.pop(context), // or custom action
                          ),
                          const Expanded(
                            child: Text(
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
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          OptionButton(
                            icon: Icons.directions_car,
                            label: "Ride Now",
                            isSelected: selected == "Ride Now",
                            onPressed: () {
                              setState(() => selected = "Ride Now");
                            },
                          ),
                          const SizedBox(width: 12),
                          OptionButton(
                            icon: Icons.person,
                            label: "For Me",
                            isSelected: selected == "For Me",
                            onPressed: () {
                              setState(() => selected = "For Me");
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      LocationTextField(
                        hintText: "Pickup Location",
                        controller: pickupController,
                        prefixIcon: Icons.my_location,
                        validator: (value) => value == null || value.isEmpty
                            ? "Please enter pickup"
                            : null,
                      ),
                      const SizedBox(height: 12),
                      LocationTextField(
                        hintText: "Where to?",
                        controller: destinationController,
                        prefixIcon: Icons.search,
                        readOnly: true,
                        onTap: () {
                          // example navigation
                          // context.push(AppRoutes.rideBookScreen.withLeadingSlash());
                        },
                        validator: (value) => value == null || value.isEmpty
                            ? "Please enter destination"
                            : null,
                      ),

                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft, // left aligned
                        child: TextButton.icon(
                          onPressed: () => context.push(
                            AppRoutes.addStopScreen.withLeadingSlash(),
                          ),
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFF1F1F1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 5,
                            ),
                            minimumSize: Size.zero, // remove default min width
                            tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap, // compact
                          ),
                          icon: const Icon(
                            Icons.add_circle,
                            color: Colors.green, // black icon
                            size: 18,
                          ),
                          label: const Text(
                            "Add Stops",
                            style: TextStyle(
                              fontFamily: "SF UI Display",
                              fontWeight: FontWeight.w500, // Medium
                              fontSize: 15,
                              height: 1.4, // line-height: 140%
                              letterSpacing: 0.0,
                              color: Color(0xFF212121), // black text
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          OptionButton(
                            icon: Icons.home,
                            label: "Home",
                            arrowDirection:
                                OptionArrowDirection.forward, // → arrow
                            onPressed: () {
                              // TODO: open home address selection
                            },
                          ),
                          const SizedBox(width: 4),
                          OptionButton(
                            icon: Icons.work,
                            label: "Work",
                            arrowDirection:
                                OptionArrowDirection.forward, // → arrow
                            onPressed: () {
                              // TODO: open work address selection
                            },
                          ),
                          const SizedBox(width: 4),
                          OptionButton(
                            icon: Icons.favorite,
                            label: "Favourite",
                            arrowDirection:
                                OptionArrowDirection.forward, // → arrow
                            onPressed: () {
                              // TODO: open favourite places
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      const Divider(height: 10),
                      const SizedBox(height: 16),

                      const Text(
                        "Recent Locations",
                        style: TextStyle(
                          fontFamily: "Poppins",
                          fontWeight: FontWeight.w600, // SemiBold
                          fontSize: 16,
                          height: 1.0, // line-height: 100%
                          letterSpacing: 0.0,
                          color: Colors.black, // optional, ensure consistency
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Recent locations
                      const _RecentLocationTile(
                        title: "Circular Quay",
                        subtitle:
                            "30 Pitt Street, Sydney Harbour Marriott, 2000",
                        distance: "12 Km",
                      ),
                      const _RecentLocationTile(
                        title: "Adelaide Oval",
                        subtitle: "War Memorial Dr, North Adelaide",
                        distance: "5.5 Km",
                      ),
                      const _RecentLocationTile(
                        title: "Semaphore Beach",
                        subtitle: "Esplanade, Semaphore, SA, 5019",
                        distance: "13 Km",
                      ),
                      const _RecentLocationTile(
                        title: "Rundle Mall",
                        subtitle: "Adelaide, SA",
                        distance: "6 Km",
                      ),
                      const _RecentLocationTile(
                        title: "Thebarton Theatre",
                        subtitle: "112 Henley Beach Rd, Torrensville, SA, 5031",
                        distance: "7 Km",
                      ),

                      const SizedBox(height: 20),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {},
                        child: const Text(
                          "Ride Now For Me",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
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
}

class _RecentLocationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String distance;

  const _RecentLocationTile({
    required this.title,
    required this.subtitle,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          leading: const Icon(Icons.location_on, color: Colors.green),
          title: Text(
            title,
            style: const TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500, // Medium
              fontSize: 14,
              height: 17 / 14, // line-height 17px
              letterSpacing: 0.0,
              color: Colors.black,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500, // Medium
              fontSize: 12,
              height: 17 / 12, // line-height 17px
              letterSpacing: 0.0,
              color: Colors.black54,
            ),
          ),
          trailing: Text(
            distance,
            style: const TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500, // Medium
              fontSize: 12,
              height: 17 / 12, // line-height 17px
              letterSpacing: 0.0,
              color: Colors.black54,
            ),
          ),
        ),
        const Divider(
          height: 0.2,
          thickness: 0.8,
          color: Color(0xFFE0E0E0), // light grey (Figma style)
          indent: 50, // align after icon
          endIndent: 12,
        ),
      ],
    );
  }
}
