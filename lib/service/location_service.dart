import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  StreamSubscription? _geoLocatorStreamSubscription;

  /// Gets the current location or last known location.
  /// If the method is called from background isolate, then [backgroundMode] should be `true`.
  Future<LocationCoordinates?> getLocation({
    bool fetchCurrentLocation = false,
    bool backgroundMode = false,
  }) async {
    try {
      if (await Geolocator.isLocationServiceEnabled()) {
        var locationPermission = await Geolocator.checkPermission();
        bool hasRequiredPermission = false;

        if (backgroundMode) {
          hasRequiredPermission =
              locationPermission == LocationPermission.always;
        } else {
          if ([
            LocationPermission.denied,
            LocationPermission.deniedForever,
            LocationPermission.unableToDetermine
          ].contains(locationPermission)) {
            locationPermission = await Geolocator.requestPermission();
          }

          hasRequiredPermission = [
            LocationPermission.whileInUse,
            LocationPermission.always
          ].contains(locationPermission);
        }

        if (hasRequiredPermission && fetchCurrentLocation) {
          var position = await Geolocator.getCurrentPosition(
            locationSettings: LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              //timeLimit: const Duration(seconds: 20),
            ),
          );
          return LocationCoordinates(position.latitude, position.longitude);
        }
      }
    } catch (e) {
      // Just for ignoring the Timeout exception and any other exception.
    }
    var lastPosition = await Geolocator.getLastKnownPosition();
    return lastPosition == null
        ? null
        : LocationCoordinates(lastPosition.latitude, lastPosition.longitude);
  }

  Future<void> askForLocation() async {
    while (!(await Geolocator.isLocationServiceEnabled())) {
      Geolocator.openLocationSettings();
    }
    return;
  }

  // Future<bool> get isLocationServiceEnabled async =>
  //     Geolocator.isLocationServiceEnabled();

  // Future<bool> get isPermissionAllowed async =>
  //     await Permission.location.status == PermissionStatus.granted;

  // Future<bool> requestPermission() async {
  //   var status = await [
  //     Permission.location,
  //     Permission.locationWhenInUse,
  //   ].request();
  //   return !status.entries
  //       .any((element) => element.value != PermissionStatus.granted);
  // }

  // Future<bool> get isPermissionPermanentlyDenied async =>
  //     await Permission.location.isPermanentlyDenied;

  Future<bool> get isPermissionAllowedAlways async =>
      LocationPermission.always == await Geolocator.checkPermission();

  Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }

  Future<Stream<LocationCoordinates>?> getLocationStream({
    required String androidForegroundNotificationTitle,
    required String androidForegroundNotificationBody,
    required String androidForegroundNotificatioIcon,
  }) async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    LocationSettings locationSettings;
    if (defaultTargetPlatform == TargetPlatform.android) {
      locationSettings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
        intervalDuration: const Duration(seconds: 10),
        //(Optional) Set foreground notification config to keep the app alive
        //when going to the background
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationText: androidForegroundNotificationBody,
          notificationTitle: androidForegroundNotificationTitle,
          notificationIcon:
              AndroidResource(name: androidForegroundNotificatioIcon),
          enableWakeLock: true,
          setOngoing: true,
        ),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      locationSettings = AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.automotiveNavigation,
        distanceFilter: 100,
        pauseLocationUpdatesAutomatically: true,
        // Only set to true if our app will be started up in the background.
        showBackgroundLocationIndicator: false,
      );
    } else {
      locationSettings = const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      );
    }
    StreamController<LocationCoordinates> controller =
        StreamController<LocationCoordinates>();
    try {
      _geoLocatorStreamSubscription =
          Geolocator.getPositionStream(locationSettings: locationSettings)
              .listen(
        (event) {
          controller.add(LocationCoordinates(event.latitude, event.longitude));
        },
        onDone: () {
          controller.close();
        },
        onError: (error) {
          controller.addError(error);
        },
      );
      controller.onCancel = () {
        _geoLocatorStreamSubscription?.cancel();
      };
    } catch (e) {
      // Just for ignoring the Timeout exception and
      // [LocationServiceDisabledException] when the user allowed access, but the location services of the device are disabled.
    }
    return controller.stream;
  }
}

class LocationCoordinates {
  late double latitude;
  late double longitude;

  LocationCoordinates(this.latitude, this.longitude);

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationCoordinates &&
          runtimeType == other.runtimeType &&
          (other.latitude.toStringAsPrecision(6) ==
                  latitude.toStringAsPrecision(6) &&
              other.longitude.toStringAsPrecision(6) ==
                  longitude.toStringAsPrecision(6));

  double distance(double endLatitude, double endLongitude) {
    return Geolocator.distanceBetween(
        latitude, longitude, endLatitude, endLongitude);
  }

  String distanceAsDisplayString(double endLatitude, double endLongitude) {
    var distance = Geolocator.distanceBetween(
        latitude, longitude, endLatitude, endLongitude);
    if (distance < 1000) {
      return "${distance.toInt()} m";
    } else if (distance < 100000) {
      var km = (distance / 1000)
          .toStringAsFixed(1)
          .replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
      return "$km km";
    } else {
      var km = (distance / 1000);
      return "${km.toInt()} km";
    }
  }

    @override
  String toString() {
    return '$latitude,$longitude';
  }

  @override
  int get hashCode => hashCode;
}
