import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle_request.dart';

class SelectedLocationsState {
  final PlaceSuggestion? pickup;
  final PlaceSuggestion? destination;
  final List<PlaceSuggestion> stops;

  SelectedLocationsState({
    this.pickup,
    this.destination,
    this.stops = const [],
  });

  List<Coordinate> get allCoordinates {
    final List<Coordinate> coords = [];
    if (pickup != null && pickup!.latitude != null && pickup!.longitude != null) {
      coords.add(Coordinate(
        lat: pickup!.latitude!, 
        lng: pickup!.longitude!, 
        label: pickup!.name, 
        address: pickup!.address,
        distanceKm: pickup!.distance ?? '0'
      ));
    }
    
    for (final stop in stops) {
      if (stop.latitude != null && stop.longitude != null) {
        coords.add(Coordinate(
          lat: stop.latitude!, 
          lng: stop.longitude!, 
          label: stop.name, 
          address: stop.address,
          distanceKm: stop.distance ?? '0'
        ));
      }
    }
    
    if (destination != null && destination!.latitude != null && destination!.longitude != null) {
      coords.add(Coordinate(
        lat: destination!.latitude!, 
        lng: destination!.longitude!, 
        label: destination!.name, 
        address: destination!.address,
        distanceKm: destination!.distance ?? '0'
      ));
    }
    return coords;
  }

  SelectedLocationsState copyWith({
    PlaceSuggestion? pickup,
    PlaceSuggestion? destination,
    List<PlaceSuggestion>? stops,
  }) {
    return SelectedLocationsState(
      pickup: pickup ?? this.pickup,
      destination: destination ?? this.destination,
      stops: stops ?? this.stops,
    );
  }
}

class SelectedLocationsNotifier extends StateNotifier<SelectedLocationsState> {
  SelectedLocationsNotifier() : super(SelectedLocationsState());

  void setPickup(PlaceSuggestion location) {
    state = state.copyWith(pickup: location);
  }

  void setDestination(PlaceSuggestion location) {
    state = state.copyWith(destination: location);
  }

  void addStop(PlaceSuggestion location) {
    state = state.copyWith(stops: [...state.stops, location]);
  }

  void removeStop(int index) {
    final newStops = [...state.stops];
    newStops.removeAt(index);
    state = state.copyWith(stops: newStops);
  }

  void updateStop(int index, PlaceSuggestion location) {
    final newStops = [...state.stops];
    newStops[index] = location;
    state = state.copyWith(stops: newStops);
  }

  void clear() {
    state = SelectedLocationsState();
  }
}

final selectedLocationsProvider = StateNotifierProvider<SelectedLocationsNotifier, SelectedLocationsState>((ref) {
  return SelectedLocationsNotifier();
});


// final selectedLocationsProvider =
//     StateNotifierProvider<SelectedLocationsNotifier, SelectedLocationsState>((ref) {
//   // Queen Victoria coordinates
//   final queenVicLat = -37.8136;
//   final queenVicLng = 144.9631;

//   // Pickup location
//   final initialPickup = PlaceSuggestion(
//     name: "Queen Victoria Market",
//     address: "Queen Victoria Market, Melbourne VIC, Australia",
//     latitude: queenVicLat,
//     longitude: queenVicLng,
//     distance: "0",
//   );

//   // Destination location
//   final initialDestination = PlaceSuggestion(
//     name: "Federation Square",
//     address: "Swanston St & Flinders St, Melbourne VIC 3000, Australia",
//     latitude: -37.8170,
//     longitude: 144.9670,
//     distance: "0",
//   );

//   // Static stops
//   final initialStops = [
//     PlaceSuggestion(
//       name: "Stop 1",
//       address: "Nearby Place 1",
//       latitude: -37.8150,
//       longitude: 144.9650,
//       distance: "0",
//     ),
//     PlaceSuggestion(
//       name: "Stop 2",
//       address: "Nearby Place 2",
//       latitude: -37.8160,
//       longitude: 144.9660,
//       distance: "0",
//     ),
//     PlaceSuggestion(
//       name: "Stop 3",
//       address: "Nearby Place 3",
//       latitude: -37.8145,
//       longitude: 144.9640,
//       distance: "0",
//     ),
//   ];

//   // Initial state
//   final initialState = SelectedLocationsState(
//     pickup: initialPickup,
//     destination: initialDestination,
//     stops: initialStops,
//   );

//   return SelectedLocationsNotifier()..state = initialState;
// });
