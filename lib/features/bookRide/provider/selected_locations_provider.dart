import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';

class SelectedLocationsState {
  final PlaceSuggestion? pickup;
  final PlaceSuggestion? destination;
  final List<PlaceSuggestion> stops;

  SelectedLocationsState({
    this.pickup,
    this.destination,
    this.stops = const [],
  });

  List<CoordinateInfo> get allCoordinates {
    debugPrint('\n📍 Accessing allCoordinates:');
    debugPrint('├─ Pickup: ${pickup?.name ?? 'null'}');
    debugPrint('├─ Stops Count: ${stops.length}');
    debugPrint('└─ Destination: ${destination?.name ?? 'null'}');

    final List<CoordinateInfo> coords = [];

    // Always add pickup first
    if (pickup != null &&
        pickup!.latitude != null &&
        pickup!.longitude != null) {
      coords.add(
        CoordinateInfo(
          lat: pickup!.latitude!,
          lng: pickup!.longitude!,
          label: pickup!.name,
          address: pickup!.address,
          distance: int.tryParse(pickup!.distance.toString()) ?? 0,
        ),
      );
    }

    // Only add actual stops (not destination)
    for (final stop in stops) {
      if (stop.latitude != null && stop.longitude != null) {
        coords.add(
          CoordinateInfo(
            lat: stop.latitude!,
            lng: stop.longitude!,
            label: stop.name,
            address: stop.address,
            distance: int.tryParse(stop.distance.toString()) ?? 0,
          ),
        );
      }
    }

    // Always add destination last
    if (destination != null &&
        destination!.latitude != null &&
        destination!.longitude != null) {
      coords.add(
        CoordinateInfo(
          lat: destination!.latitude!,
          lng: destination!.longitude!,
          label: destination!.name,
          address: destination!.address,
          distance: int.tryParse(destination!.distance.toString()) ?? 0,
        ),
      );
    }

    return coords;
  }

  /// Get all valid locations (pickup + stops + destination)
  List<PlaceSuggestion> get allLocations {
    debugPrint('\n📍 Accessing allLocations:');
    debugPrint('├─ Pickup: ${pickup?.name ?? 'null'}');
    debugPrint('├─ Stops: ${stops.map((s) => s.name).join(', ')}');
    debugPrint('└─ Destination: ${destination?.name ?? 'null'}');

    final List<PlaceSuggestion> locations = [];

    if (pickup != null) locations.add(pickup!);
    locations.addAll(stops);
    if (destination != null) locations.add(destination!);

    return locations;
  }

  /// Get location summary for debugging
  String get locationSummary {
    debugPrint('\n📍 Generating Location Summary');
    final buffer = StringBuffer();
    buffer.writeln('Pickup: ${pickup?.name ?? "Not set"}');
    if (stops.isNotEmpty) {
      buffer.writeln('Stops (${stops.length}):');
      for (int i = 0; i < stops.length; i++) {
        buffer.writeln('  ${i + 1}. ${stops[i].name}');
      }
    }
    buffer.writeln('Destination: ${destination?.name ?? "Not set"}');
    return buffer.toString();
  }

  bool get isRouteComplete {
    final complete = pickup != null &&
        destination != null &&
        pickup!.latitude != null &&
        pickup!.longitude != null &&
        destination!.latitude != null &&
        destination!.longitude != null;
        
    debugPrint('\n📍 Checking Route Complete: $complete');
    debugPrint('├─ Pickup: ${pickup?.name ?? 'null'} (${pickup?.latitude}, ${pickup?.longitude})');
    debugPrint('└─ Destination: ${destination?.name ?? 'null'} (${destination?.latitude}, ${destination?.longitude})');
    
    return complete;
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

// Create a function to connect the two providers
void updateLocationsFromFareEstimate(WidgetRef ref, Map<String, dynamic> estimateData) {
  if (estimateData.containsKey('coordinates')) {
    final locationsNotifier = ref.read(selectedLocationsProvider.notifier);
    locationsNotifier.updateFromFareEstimate(estimateData);
  }
}

class SelectedLocationsNotifier extends StateNotifier<SelectedLocationsState> {
  SelectedLocationsNotifier() : super(SelectedLocationsState());

  void clearAllLocations() {
    try {
      debugPrint('\n🔄 DEBUG: Clearing All Locations');
      debugPrint('├─ Previous State:');
      debugPrint('│  ├─ Pickup: ${state.pickup?.name ?? 'null'}');
      debugPrint('│  ├─ Stops Count: ${state.stops.length}');
      debugPrint('│  └─ Destination: ${state.destination?.name ?? 'null'}');
      
      state = SelectedLocationsState();
      
      debugPrint('└─ All Locations Cleared ✅\n');
    } catch (e) {
      debugPrint('❌ ERROR in clearAllLocations: $e');
    }
  }

  void setPickup(PlaceSuggestion? location) {
    try {
      debugPrint('\n🔍 DEBUG: Setting Pickup Location');
      debugPrint('├─ Previous State:');
      debugPrint('│  ├─ Pickup: ${state.pickup?.name ?? 'null'}');
      debugPrint('│  ├─ Address: ${state.pickup?.address ?? 'null'}');
      debugPrint('│  └─ Coordinates: (${state.pickup?.latitude}, ${state.pickup?.longitude})');
      
      debugPrint('├─ New Location:');
      debugPrint('│  ├─ Name: ${location?.name ?? 'null'}');
      debugPrint('│  ├─ Address: ${location?.address ?? 'null'}');
      debugPrint('│  └─ Coordinates: (${location?.latitude}, ${location?.longitude})');

      state = state.copyWith(pickup: location);

      debugPrint('└─ Update Complete ✅\n');
    } catch (e, stack) {
      debugPrint('❌ ERROR in setPickup: $e');
      debugPrint('Stack trace: $stack');
    }
  }

  void setDestination(PlaceSuggestion location) {
    try {
      debugPrint('\n🔍 DEBUG: Setting Destination');
      debugPrint('├─ Previous: ${state.destination?.name ?? 'null'}');
      debugPrint('├─ New: ${location.name}');
      state = state.copyWith(destination: location);
      debugPrint('└─ Destination Updated ✅\n');
    } catch (e) {
      debugPrint('❌ ERROR in setDestination: $e');
    }
  }

  void addStop(PlaceSuggestion location) {
    try {
      debugPrint('\n🔍 DEBUG: Adding Stop');
      debugPrint('├─ Current Stops Count: ${state.stops.length}');
      debugPrint('├─ Adding Stop: ${location.name}');
      final newStops = [...state.stops, location];
      state = state.copyWith(stops: newStops);
      debugPrint('└─ Stop Added ✅ (New Count: ${newStops.length})\n');
    } catch (e) {
      debugPrint('❌ ERROR in addStop: $e');
    }
  }

  void removeStop(int index) {
    final newStops = [...state.stops];
    newStops.removeAt(index);
    state = state.copyWith(stops: newStops);
  }

  void updateStop(int index, PlaceSuggestion location) {
    final newStops = [...state.stops];
    if (index >= 0 && index < newStops.length) {
      newStops[index] = location;
      state = state.copyWith(stops: newStops);
    }
  }

  void reorderStops(List<PlaceSuggestion> newStops) {
    state = state.copyWith(stops: List.from(newStops));
  }
  void clearStops() {
    debugPrint('🧹 Clearing all stops');
    debugPrint('├─ Current stops count: ${state.stops.length}');
    
    // Preserve pickup and destination, clear only stops
    state = SelectedLocationsState(
      pickup: state.pickup,
      destination: state.destination,
      stops: [], // Clear all stops
    );
    
    debugPrint('└─ Stops cleared ✅');
  }


  void clear() {
    state = SelectedLocationsState();
  }

  /// Update locations from fare estimate API response
  void updateFromFareEstimate(Map<String, dynamic> estimateData) {
    debugPrint('Updating locations from fare estimate: $estimateData');
    
    if (estimateData.containsKey('coordinates') && estimateData['coordinates'] is List) {
      final coordinates = estimateData['coordinates'] as List;
      
      if (coordinates.isEmpty) {
        debugPrint('No coordinates found in fare estimate');
        return;
      }
      
      // Extract intermediate stops
      final List<PlaceSuggestion> newStops = [];
      PlaceSuggestion? newPickup;
      PlaceSuggestion? newDestination;
      
      // Process all coordinates (skip first and last as they are pickup and destination)
      for (int i = 0; i < coordinates.length; i++) {
        final coord = coordinates[i];
        
        // Skip invalid coordinates
        if (coord == null || 
            !coord.containsKey('lat') || 
            !coord.containsKey('lng') || 
            coord['lat'] == null || 
            coord['lng'] == null) {
          continue;
        }
        
        // Create a PlaceSuggestion from the coordinate
        final suggestion = PlaceSuggestion(
          name: coord['label'] ?? '',
          address: coord['address'] ?? '',
          latitude: coord['lat'] is double ? coord['lat'] : double.tryParse(coord['lat'].toString()),
          longitude: coord['lng'] is double ? coord['lng'] : double.tryParse(coord['lng'].toString()),
          distance: coord.containsKey('distanceMeters') ? coord['distanceMeters'].toString() : '0',
        );
        
        // First coordinate is pickup
        if (i == 0) {
          newPickup = suggestion;
        } 
        // Last coordinate is destination
        else if (i == coordinates.length - 1) {
          newDestination = suggestion;
        }
        // Middle coordinates are stops
        else {
          newStops.add(suggestion);
        }
      }
      
      // Reset state with only new pickup, stops, and destination
      state = SelectedLocationsState(
        pickup: newPickup,
        destination: newDestination,
        stops: newStops,
      );
      
      debugPrint('Updated locations from fare estimate:');
      debugPrint('Pickup: ${state.pickup?.name}');
      debugPrint('Stops: ${state.stops.map((s) => s.name).toList()}');
      debugPrint('Destination: ${state.destination?.name}');
    } else {
      debugPrint('No valid coordinates found in fare estimate data');
    }
  }
}

final selectedLocationsProvider = StateNotifierProvider<SelectedLocationsNotifier, SelectedLocationsState>((ref) {
  return SelectedLocationsNotifier();
});
