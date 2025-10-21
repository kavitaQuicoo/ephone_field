import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:dio/dio.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/models/ride_status_modal.dart';

/// Create a new reusable component for driver rating
class RideRatingComponent {
  static void showRatingFlow({
    required BuildContext context,
    required String driverName,
    required String rideGuid,
    VoidCallback? onComplete,
  }) {
    // Check if context is still valid before showing bottom sheet
    if (!context.mounted) return;

    _showFirstRatingSheet(context, driverName, rideGuid);
  }

  // Add rating submission function
  static Future<bool> _submitRating({
    required String rideGuid,
    required double rating,
    String? comment,
  }) async {
    try {
      // Validate rideGuid to avoid 601 error
      if (rideGuid.isEmpty) {
        print("Rating submission error: Empty rideGuid");
        return false;
      }

      // Convert rating from 1-5 scale to 1-100 scale
      final rateValue = (rating * 20).toInt().toString();

      final authStorage = GetIt.I<IAuthLocalStorageService>();
      var token = authStorage.getAccessToken();

      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $token';

      final response = await dio.post(
        '${APIService.instance.baseUrl}/ride/rate',
        data: {
          "rideGuid": rideGuid,
          "rate": rateValue,
          "rateComment": comment ?? "Good service",
        },
      );
      print("====response: ${response.data}");
      if (response.statusCode == 200 && response.data != null) {
        final responseCode = response.data['responseCode'] as int?;
        return responseCode == 0; // Success if responseCode is 0
      }

      return false;
    } catch (e) {
      print("Rating submission error: $e");
      return false;
    }
  }

  static void _showFirstRatingSheet(
    BuildContext context,
    String driverName,
    String rideGuid,
  ) {
    double rating = 0;

    // Check if context is still valid before showing bottom sheet
    if (!context.mounted) return;

    // Add overlay with skip button at top-right of screen
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {
              // Remove overlay and pop bottom sheet
              overlayEntry?.remove();
              Navigator.of(context).pop();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.close, color: Colors.black87, size: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Insert overlay when bottom sheet is shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Overlay.of(context).insert(overlayEntry!);
    });

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      elevation: 10,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.45,
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Color(0x40898989),
                offset: Offset(10, 2),
                blurRadius: 16,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 24),
                Text(
                  'Rate your Driver',
                  style: TextStyle(
                    color: Color(0xff212121),
                    fontFamily: 'SF UI Display',
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    height: 1.25,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  driverName,
                  style: TextStyle(
                    color: Color(0xff212121),
                    fontFamily: 'SF UI Display',
                    fontWeight: FontWeight.w500,
                    fontSize: 20,
                    height: 1.25,
                    letterSpacing: 0.0,
                  ),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      padding: EdgeInsets.symmetric(horizontal: 5),
                      icon: Icon(
                        index < rating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: Colors.amber,
                        size: 40,
                      ),
                      onPressed: () {
                        setState(() {
                          rating = index + 1;
                        });

                        // Check if context is still valid before popping
                        if (context.mounted) {
                          // Remove overlay before popping
                          overlayEntry?.remove();
                          Navigator.pop(context);
                          _showSecondRatingSheet(
                            context,
                            rating,
                            rideGuid,
                            driverName,
                          );
                        }
                      },
                    );
                  }),
                ),
                SizedBox(height: 45),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      // Ensure overlay is removed when bottom sheet is closed
      overlayEntry?.remove();
    });
  }

  static void _showSecondRatingSheet(
    BuildContext context,
    double rating,
    String rideGuid,
    String driverName,
  ) {
    // Check if context is still valid before showing bottom sheet
    if (!context.mounted) return;

    List<String> selectedTags = [];

    // Add overlay with skip button at top-right of screen
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {
              // Remove overlay and pop bottom sheet
              overlayEntry?.remove();
              Navigator.of(context).pop();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.close, color: Colors.black87, size: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Insert overlay when bottom sheet is shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Overlay.of(context).insert(overlayEntry!);
    });

    // Function to get rating text based on rating value
    String getRatingText(double rating) {
      switch (rating.toInt()) {
        case 1:
          return 'Terrible';
        case 2:
          return 'Below-Par';
        case 3:
          return 'Pleasant';
        case 4:
          return 'Solid';
        case 5:
          return 'Fantastic';
        default:
          return 'Good';
      }
    }

    // Function to get feedback question based on rating
    String getFeedbackQuestion(double rating) {
      if (rating >= 4) {
        return 'What did you like about the ride?';
      } else if (rating == 3) {
        return 'How could your experience be better?';
      } else {
        return 'What went wrong during your ride?';
      }
    }

    // Function to get feedback options based on rating
    List<String> getFeedbackOptions(double rating) {
      switch (rating.toInt()) {
        case 1:
          return [
            'Was rude or unprofessional',
            'Reckless driving',
            'Dirty/smelly vehicle',
            'Ended trip early',
            'Wrong route',
            'Felt unsafe',
          ];
        case 2:
          return [
            'Late pickup',
            'Dirty/smelly vehicle',
            'Driver seemed distracted',
            'Didn’t follow route',
            'Driver was rude',
            'Distracted by phone',
          ];
        case 3:
          return [
            'Route could’ve been better',
            'Delay in pickup',
            'Radio/music too loud',
            'Ignored my requests',
            'Talked too much',
          ];
        case 4:
          return [
            'Friendly and polite driver',
            'Vehicle cleanliness',
            'Smooth driving',
            'Timely pickup and drop',
          ];
        case 5:
          return [
            'Outstanding service',
            'Extremely polite and professional',
            'Vehicle cleanliness',
            'Smooth and safe ride',
            'Went above expectations',
            'Great conversation or positive attitude',
          ];
        default:
          return ['Overall experience'];
      }
    }

    // Check if feedback selection is required (not required for 5 stars)
    bool isFeedbackRequired() {
      return rating < 5;
    }

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      elevation: 10,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Allow updating the rating in this sheet too
          void updateRating(double newRating) {
            setState(() {
              rating = newRating;
              // Clear selected tags if rating category changes
              selectedTags.clear();
            });
          }

          // Check if submit button should be enabled
          bool canSubmit() {
            if (rating == 5) {
              return true; // Always allow submit for 5 stars
            }
            return selectedTags.isNotEmpty; // Require selection for < 5 stars
          }

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x40898989),
                  offset: Offset(10, 2),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 20),
                  Text(
                    'Rate your Driver',
                    style: TextStyle(
                      color: Color(0xff212121),
                      fontFamily: 'SF UI Display',
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      height: 1.25,
                      letterSpacing: 0,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    driverName,
                    style: TextStyle(
                      color: Color(0xff212121),
                      fontFamily: 'SF UI Display',
                      fontWeight: FontWeight.w500,
                      fontSize: 20,
                      height: 1.25,
                      letterSpacing: 0.0,
                    ),
                  ),

                  Text(
                    getRatingText(rating),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  // Make stars tappable to update rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        constraints: BoxConstraints(),
                        icon: Icon(
                          index < rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () {
                          updateRating(index + 1.0);
                        },
                      );
                    }),
                  ),
                  Divider(),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        getFeedbackQuestion(rating),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      if (isFeedbackRequired())
                        Text(
                          ' *',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                        ),
                      if (rating == 5)
                        Text(
                          ' (Optional)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: getFeedbackOptions(rating).map((label) {
                      final isSelected = selectedTags.contains(label);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedTags.remove(label); // fix here
                            } else {
                              selectedTags.add(label); // fix here
                            }
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 10,
                          ),
                          decoration: isSelected
                              ? BoxDecoration(
                                  color: Color(0xFFEEFFC8),
                                  border: Border.all(
                                    color: Color(0xFFC8EC77),
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                )
                              : BoxDecoration(
                                  color: Color(0xFFF1F1F1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                          child: Text(
                            label,
                            style: TextStyle(color: Colors.black, fontSize: 14),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: !canSubmit()
                        ? null
                        : () async {
                            // Check if context is still valid before proceeding
                            if (!context.mounted) return;

                            // Show loading indicator
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (dialogContext) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );

                            // Submit rating to API
                            final comment = selectedTags.isNotEmpty
                                ? selectedTags.join(", ")
                                : null;

                            final success = await _submitRating(
                              rideGuid: rideGuid,
                              rating: rating,
                              comment: comment,
                            );

                            // Check if context is still valid before manipulating Navigator
                            if (!context.mounted) return;

                            // Hide loading indicator
                            Navigator.pop(context);

                            // Remove overlay before popping
                            overlayEntry?.remove();

                            // Close current sheet
                            Navigator.pop(context);

                            // Only show thank you if API call was successful or check context again
                            if (context.mounted) {
                              _showThankYouSheet(context);
                            }
                          },
                    style: !canSubmit()
                        ? AppStyles.primaryButton.copyWith(
                            backgroundColor: WidgetStateProperty.all(
                              Colors.grey[300],
                            ),
                          )
                        : AppStyles.primaryButton,
                    child: Text(
                      'Submit',
                      style: TextStyle(
                        color: !canSubmit() ? Colors.grey[600] : Colors.white,
                      ),
                    ),
                  ),
                  if (!canSubmit() && isFeedbackRequired())
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Please select at least one reason',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    ).then((_) {
      // Ensure overlay is removed when bottom sheet is closed
      overlayEntry?.remove();
    });
  }

  static void _showThankYouSheet(BuildContext context) {
    if (!context.mounted) return;

    bool hasNavigated = false;

    // Add overlay with skip button
    OverlayEntry? overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: () {
              // Remove overlay and pop bottom sheet
              overlayEntry?.remove();
              hasNavigated = true;
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.close, color: Colors.black87, size: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Rest of thank you sheet code...
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      elevation: 10,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.55,
      ),
      builder: (bottomSheetContext) {
        // Insert overlay when bottom sheet is shown
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Overlay.of(bottomSheetContext).insert(overlayEntry!);
        });

        // Auto-close after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (!bottomSheetContext.mounted || hasNavigated) return;
          hasNavigated = true;
          overlayEntry?.remove();
          Navigator.of(bottomSheetContext, rootNavigator: true).pop();
        });

        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Color(0x40898989),
                offset: Offset(10, 2),
                blurRadius: 16,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              SvgPicture.asset('assets/svg/rating_done.svg'),
              const SizedBox(height: 16),
              const Text(
                'Thank you for your response',
                style: TextStyle(
                  fontFamily: 'SF UI Display',
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  height: 1.25,
                  color: Color(0xFF212121),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    ).then((_) {
      // Ensure overlay is removed when bottom sheet is closed
      overlayEntry?.remove();
    });
  }
}

class RideCompletedScreen extends ConsumerStatefulWidget {
  const RideCompletedScreen({Key? key, required this.rideData})
    : super(key: key);

  final RideStatusModel rideData;

  @override
  ConsumerState<RideCompletedScreen> createState() =>
      _RideCompletedScreenState();
}

class _RideCompletedScreenState extends ConsumerState<RideCompletedScreen> {
  Timer? _navigationTimer;

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    _navigationTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      final RideStatusModel rideData = widget.rideData;
      final rideGuid = rideData.data!.rideGuid ?? '';
      final driverName = rideData.data!.driver!.firstName ?? 'Driver';

      context.go(
        AppRoutes.rideLocationScreen.withLeadingSlash(),
        extra: {
          "showRatingFlow": true,
          "rideGuid": rideGuid,
          "driverName": driverName,
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final RideStatusModel rideData = widget.rideData;
    final duration = rideData.data!.rideCompletedMins ?? '';

    return PopScope(
      canPop: false,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              const SizedBox(height: 46),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: SizedBox(
                  width: 371,
                  height: 75,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      // Road (progress bar)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2.5),
                        child: const LinearProgressIndicator(
                          value: 1.0, // full progress
                          backgroundColor: Color(0xFFE0E0E0),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFFCCFF00),
                          ),
                          minHeight: 5,
                        ),
                      ),

                      // Car icon (right end par)
                      Positioned(
                        right: 0,
                        bottom: 41, // adjust to align with line
                        child: SvgPicture.asset(
                          'assets/svg/car_end.svg',
                          width: 16,
                          height: 16,
                        ),
                      ),

                      Positioned(
                        left: 0,
                        top: -1, // adjust to align with line
                        child: Text(
                          'Reached Destination in $duration mins',

                          style: const TextStyle(
                            fontFamily: 'SF UI Display',
                            fontWeight: FontWeight.w600,
                            fontSize: 19,
                            height: 1.4,
                            letterSpacing: 0.0,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  height: 179,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0x4DE2FDA4),
                    border: Border.all(
                      color: const Color(0xFFBABABA),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.black,
                        child: Icon(Icons.check, color: Colors.white, size: 28),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Your Trip Ended',
                        style: TextStyle(
                          fontFamily: 'SF UI Display',
                          fontWeight: FontWeight.w600,
                          fontStyle: FontStyle.normal,
                          fontSize: 18,
                          height: 1.0,
                          letterSpacing: 0.0,
                          color: Color(0xff212121),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Thanks for riding with Quicoo',
                        style: TextStyle(
                          fontFamily: 'SF UI Display',
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.normal,
                          fontSize: 12,
                          height: 1.0,
                          letterSpacing: 0.0,
                          color: Color(0xFF6A6A6A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
