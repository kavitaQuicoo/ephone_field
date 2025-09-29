import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_completed_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/ride_options_selector.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/book_ride_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_polling_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';
import 'package:quicoo_driver_app/features/map/nb_pick_location_widget.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';

import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:quicoo_driver_app/main.dart';

class RideLocationScreen extends ConsumerStatefulWidget {
  final bool showRatingFlow;
  const RideLocationScreen({required this.showRatingFlow, super.key});

  @override
  ConsumerState<RideLocationScreen> createState() => _RideLocationScreenState();
}

class _RideLocationScreenState extends ConsumerState<RideLocationScreen> {
  bool _isRatingShown = false;
  Timer? _ratingTimer;
  String? _driverName = "";

  @override
  void initState() {
    super.initState();
    _getCurrentLocationWithProvider();
    GetIt.I<IAuthLocalStorageService>().saveLastOnboardingScreen(
      AppRoutes.rideLocationScreen,
    );
    if (widget.showRatingFlow) {
      _scheduleRatingFlow();
    }
  }

  @override
  void dispose() {
    _ratingTimer?.cancel();
    super.dispose();
  }
void _scheduleRatingFlow() {
  _ratingTimer = Timer(const Duration(seconds: 2), () async {
    if (!mounted) return;
    if (_isRatingShown) return;
    _isRatingShown = true;

    final driver = ref.watch(driverDetailProvider);
    if (driver != null) {
      _driverName = "${driver.firstName ?? ''} ${driver.lastName ?? ''}";
    }

    String rideGuid =
        "temp_ride_guid_${DateTime.now().millisecondsSinceEpoch}";

    final bookRideState = ref.read(bookRideProvider);
    final guid = bookRideState.data?.data?.rideGuid;
    if (guid != null && guid.isNotEmpty) {
      rideGuid = guid;
    }

    if (!mounted) return; // ✅ check before calling the sheet
     RideRatingComponent.showRatingFlow(
      context: context,
      driverName: _driverName?.trim() ?? "Driver",
      rideGuid: rideGuid,
    );

  });
}


  Future<void> _getCurrentLocationWithProvider() async {
    final container = ProviderScope.containerOf(context, listen: false);
    await container.read(locationProvider.notifier).getCurrentLocation();
    final locState = container.read(locationProvider);
    if (locState.position != null) {
      setState(() {
        _currentLocation = LatLng(
          locState.position!.latitude,
          locState.position!.longitude,
        );
      });
    }
  }

  String locationTrackImage = Assets.images.locationIcon.path;
  LatLng? _currentLocation;

  var isDialOpen = ValueNotifier<bool>(false);

  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      body: Stack(
        children: [
          NbPickLocationWidget(
            apiKey: AppConstants.nextBillionKey,
            onLocationPicked: (latlng) {
              setState(() {
                _currentLocation = latlng;
              });
            },
          ),

          Positioned(
            top: 36,
            left: 26,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: Icon(Icons.arrow_back),
                onPressed: null,
                // onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.45,
            maxChildSize: 0.65,
            builder: (context, scrollController) {
              return Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.62,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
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
                        const SizedBox(height: 8),
                        Text(
                          "Book a Ride",
                          style: AppStyles.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "Select Your Destination",
                          style: AppStyles.title,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),

                        // Option Buttons
                        const RideOptionsSelector(),

                        const SizedBox(height: 24),

                        TextFormField(
                          onTap: () async {
                            if (_currentLocation != null) {
                              final addressAsync = ref.read(
                                addressFromLatLngProvider(
                                  _currentLocation!,
                                ).future,
                              );
                              final locationString = await addressAsync;
                              context.push(
                                AppRoutes.rideBookScreen.withLeadingSlash(),
                                extra: locationString,
                              );
                            }
                          },
                          readOnly: true,
                          decoration: InputDecoration(hintText: 'Where to?'),
                        ),

                        const SizedBox(height: 16),

                        _buildPromoBanner("assets/bookRide/banner1.png"),
                        const SizedBox(height: 20),

                        _buildPromoBanner("assets/bookRide/banner2.png"),
                        const SizedBox(height: 16),
                      ],
                    ),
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
