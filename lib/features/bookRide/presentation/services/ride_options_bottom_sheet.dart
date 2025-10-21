import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_rider_screen.dart';

class RideOptionsBottomSheet {
  static void showRideTimeOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _RideTimeSheet(ref: ref),
    );
  }

  static void showRiderOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => RiderTypeSheet(ref: ref),
    );
  }
}

class _RideTimeSheet extends StatelessWidget {
  final WidgetRef ref;

  const _RideTimeSheet({required this.ref});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // const Text(
          //   "Schedule a ride",
          //   style: TextStyle(
          //     fontSize: 18,
          //     fontWeight: FontWeight.w600,
          //     fontFamily: "SF UI Display",
          //   ),
          // ),
          // const SizedBox(height: 8),
          // const Text(
          //   "Choose when you want to be picked up",
          //   style: TextStyle(
          //     fontSize: 14,
          //     color: Colors.black54,
          //     fontFamily: "SF UI Display",
          //   ),
          // ),
          const SizedBox(height: 24),
          _buildOption(
            title: "Ride now",
            subtitle: "Get picked up as soon as possible",
            icon: Icons.directions_car,
            onTap: () {
              ref.read(rideOptionsProvider.notifier).updateRideTime("Ride Now");
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          _buildOption(
            title: "Schedule for later",
            subtitle: "Book a ride for a future time",
            icon: Icons.schedule,
            onTap: () {
              Fluttertoast.showToast(
                msg: "Coming soon 👀",
                backgroundColor: Colors.black87,
                textColor: Colors.white,
                fontSize: 14,
                gravity: ToastGravity.BOTTOM,
              );

              // ref
              //     .read(rideOptionsProvider.notifier)
              //     .updateRideTime("For Later");
              // Navigator.pop(context);
              // Show date time picker implementation would go here
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                "Done",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.black),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      fontFamily: "SF UI Display",
                    ),
                  ),
                  // const SizedBox(height: 2),
                  // Text(
                  //   subtitle,
                  //   style: TextStyle(
                  //     fontSize: 13,
                  //     color: Colors.grey.shade700,
                  //     fontFamily: "SF UI Display",
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RiderTypeSheet extends StatelessWidget {
  final WidgetRef ref;

  const RiderTypeSheet({super.key, required this.ref});

  @override
  Widget build(BuildContext context) {
    final riderOptions = ["For Me", "For Someone Else"];
    final selectedRider = ref.watch(
      rideOptionsProvider.select((state) => state.selectedRiderType),
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),

            // Rider options with elevation
            for (int index = 0; index < riderOptions.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: Colors.white,
                  elevation: selectedRider == riderOptions[index] ? 4 : 1,
                  shadowColor: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (riderOptions[index] == "For Someone Else") {
                        Fluttertoast.showToast(
                          msg: "Coming soon 👀",
                          backgroundColor: Colors.black87,
                          textColor: Colors.white,
                          fontSize: 14,
                          gravity: ToastGravity.BOTTOM,
                        );
                        return;
                      }

                      ref
                          .read(rideOptionsProvider.notifier)
                          .updateRiderType(riderOptions[index]);
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            riderOptions[index],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: selectedRider == riderOptions[index]
                                  ? Colors.black
                                  : Colors.black87,
                            ),
                          ),
                          if (selectedRider == riderOptions[index])
                            const Icon(
                              Icons.check_circle,
                              color: Colors.black,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}







// class _RiderTypeSheet extends StatefulWidget {
//   final WidgetRef ref;

//   const _RiderTypeSheet({required this.ref});

//   @override
//   State<_RiderTypeSheet> createState() => _RiderTypeSheetState();
// }

// class _RiderTypeSheetState extends State<_RiderTypeSheet> {
//   final searchController = TextEditingController();
//   int? selectedRiderIndex;
//   bool showAddForm = false;

//   @override
//   Widget build(BuildContext context) {
//     return DraggableScrollableSheet(
//       initialChildSize: 0.67,
//       minChildSize: 0.3,
//       maxChildSize: 0.95,
//       builder: (context, scrollController) => Container(
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.start,

//           children: [
//             // Handle bar
//             Center(
//               child: Column(
//                 children: [
//                   Container(
//                     margin: const EdgeInsets.symmetric(vertical: 8),
//                     width: 40,
//                     height: 4,
//                     decoration: BoxDecoration(
//                       color: Colors.grey[300],
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Divider(
//                           color: Colors.grey[300],
//                           thickness: 1,
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 16),
//                         child: Text(
//                           "Or",
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.grey[600],
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                       Expanded(
//                         child: Divider(
//                           color: Colors.grey[300],
//                           thickness: 1,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             // Header
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       IconButton(
//                         icon: const Icon(Icons.arrow_back),
//                         onPressed: () {
//                           Navigator.pop(context);
//                         },
//                       ),
//                       Text(
//                         showAddForm ? "Add Rider" : "Pick a rider",
//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w600,
//                           fontFamily: "SF UI Display",
//                         ),
//                       ),
//                     ],
//                   ),
//                   if (!showAddForm) ...[
//                     const SizedBox(height: 16),
//                     TextField(
//                       controller: searchController,
//                       decoration: InputDecoration(
//                         hintText: "Search name or number",
//                         prefixIcon: const Icon(Icons.search),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade300),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.grey.shade300),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
            
//             Expanded(
//               child: _buildContactsList(scrollController),
//             ),

//             // Bottom Button
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(16),
//               child: ElevatedButton(
//                 onPressed: selectedRiderIndex != null 
//                   ? () {
//                       widget.ref.read(rideOptionsProvider.notifier)
//                           .updateRiderType("Rohit Samyal");
//                       Navigator.pop(context);
//                     }
//                   : null,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.black,
//                   foregroundColor: Colors.limeAccent,
//                   disabledBackgroundColor: Colors.grey[300],
//                   disabledForegroundColor: Colors.grey[600],
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: const Text(
//                   "Next",
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     fontFamily: "SF UI Display",
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

  // Widget _buildContactsList(ScrollController scrollController) {
  //   return Column(
  //     children: [
  //       Expanded(
  //         child: ListView(
  //           controller: scrollController,
  //           padding: const EdgeInsets.all(16),
  //           children: [
  //             ...List.generate(4, (index) => _buildSelectableRiderTile(
  //               name: "Rohit Samyal",
  //               image: "assets/images/user_profile.png",
  //               index: index,
  //             )),
  //             // Add new contact option
  //             ListTile(
  //               leading: CircleAvatar(
  //                 backgroundColor: Colors.grey[200],
  //                 child: const Icon(Icons.person_add, color: Colors.black),
  //               ),
  //               title: const Text(
  //                 "Add new contact",
  //                 style: TextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.w500,
  //                   fontFamily: "SF UI Display",
  //                 ),
  //               ),
  //               onTap: () => Navigator.of(context).push(
  //                 MaterialPageRoute(builder: (_) => const AddRiderScreen()),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }





//   Widget _buildSelectableRiderTile({
//     required String name,
//     required String image,
//     required int index,
//   }) {
//     final isSelected = selectedRiderIndex == index;
//     return ListTile(
//       leading: CircleAvatar(
//         backgroundImage: AssetImage(image),
//       ),
//       title: Text(
//         name,
//         style: const TextStyle(
//           fontWeight: FontWeight.w500,
//           fontSize: 16,
//           fontFamily: "SF UI Display",
//         ),
//       ),
//       trailing: Container(
//         width: 24,
//         height: 24,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           border: Border.all(
//             color: isSelected ? Colors.green : Colors.grey.shade300,
//             width: 2,
//           ),
//           color: isSelected ? Colors.green : Colors.transparent,
//         ),
//         child: isSelected 
//           ? const Icon(Icons.check, size: 16, color: Colors.white)
//           : null,
//       ),
//       onTap: () => setState(() => selectedRiderIndex = index),
//     );
//   }
// }