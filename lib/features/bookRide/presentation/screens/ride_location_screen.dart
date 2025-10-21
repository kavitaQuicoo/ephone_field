import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import 'package:quicoo_driver_app/core/constants/app_constants.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/ride_completed_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_navigation_handler.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_polling_provider.dart';
import 'package:quicoo_driver_app/features/map/nb_pick_location_widget.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_status_provider.dart';

class RideLocationScreen extends ConsumerStatefulWidget {
  final bool showRatingFlow;
  final String? rideGuid;
  final String? driverName;

  const RideLocationScreen({
    Key? key,
    this.showRatingFlow = false,
    this.rideGuid,
    this.driverName,
  }) : super(key: key);

  @override
  ConsumerState<RideLocationScreen> createState() => _RideLocationScreenState();
}

class _RideLocationScreenState extends ConsumerState<RideLocationScreen> {
  Timer? _navigationTimer;
  String? _currentStatus;
  String? _rideGuid;

  LatLng? _currentLocation;

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scaffoldKey2 = GlobalKey<ScaffoldState>();

  var isDialOpen = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();

    // Start ride status polling
    ref.read(rideStatusPollingProvider)(start: true, isHistory: true);

    // Trigger initial location update
    ref.read(locationProvider.notifier).updateCurrentLocation();

    // Show rating flow if needed
    if (widget.showRatingFlow && widget.rideGuid?.isNotEmpty == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          RideRatingComponent.showRatingFlow(
            context: context,
            driverName: widget.driverName ?? "Driver",
            rideGuid: widget.rideGuid ?? "",
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rideStatusModel = ref.watch(rideStatusProvider);

    if (rideStatusModel?.data != null) {
      _currentStatus = rideStatusModel?.data?.status.toString();
      _rideGuid = rideStatusModel?.data?.rideGuid.toString();
    }

    final showMap =
        _currentStatus == 'null' ||
        _currentStatus == "Completed" ||
        _currentStatus == "Cancelled";

    return Scaffold(
      key: showMap ? _scaffoldKey2 : _scaffoldKey,
      body: NbPickLocationWidget(apiKey: AppConstants.nextBillionKey),
      floatingActionButton: showMap
          ? null
          : _buildActiveRideFAB(_currentStatus, _rideGuid),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget? _buildActiveRideFAB(String? status, String? rideGuid) {
    if (rideGuid == null ||
        rideGuid.isEmpty ||
        status == null ||
        status.isEmpty ||
        status.toLowerCase() == 'completed') {
      return null;
    }

    String msg = status == "Requested"
        ? "Booking your ride"
        : status == "Assigned"
        ? "Your rider is arriving"
        : status == "Arrived"
        ? "Rider has arrived"
        : status == "Ongoing"
        ? "Reaching destination in"
        : "";

    return SizedBox(
      width: double.infinity,
      height: 71,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xffF5BC2F),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          elevation: 6,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
        onPressed: () {
          ref.read(rideStatusPollingProvider)(start: false);
          handleRideStatusNavigation(context, status, rideGuid, ref);
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(width: 30),
            Expanded(
              child: Center(
                child: Text(
                  msg,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.black,
                size: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
