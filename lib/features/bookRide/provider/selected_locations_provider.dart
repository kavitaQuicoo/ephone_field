import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/models/vehicle_request.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/place_suggestion_provider.dart';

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
      coords.add(Coordinate(lat: pickup!.latitude!, lng: pickup!.longitude!, label: pickup!.name, address: pickup!.address  ));
    }
    for (final stop in stops) {
      if (stop.latitude != null && stop.longitude != null) {
        coords.add(Coordinate(lat: stop.latitude!, lng: stop.longitude!, label: stop.name, address: stop.address ));
      }
    }
    if (destination != null && destination!.latitude != null && destination!.longitude != null) {
      coords.add(Coordinate(lat: destination!.latitude!, lng: destination!.longitude!, label: destination!.name, address: destination!.address ));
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