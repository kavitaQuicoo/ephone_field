import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';

class RecentLocationsStorage {
  final GetStorage _storage = GetStorage();
  static const _recentLocationsKey = 'recent_locations';
  static const int _maxRecentLocations = 3;

  List<PlaceSuggestion> getRecentLocations() {
    try {
      final dynamic rawData = _storage.read(_recentLocationsKey);
      if (rawData == null) return [];
      
      // Ensure we have a List<String>
      final List<String> savedLocations = (rawData as List).map((e) => e.toString()).toList();
      
      return savedLocations
          .map((str) => PlaceSuggestion.fromJson(jsonDecode(str)))
          .toList();
    } catch (e) {
      debugPrint('Error reading recent locations: $e');
      return [];
    }
  }

  Future<void> addRecentLocation(PlaceSuggestion location) async {
    try {
      final locations = getRecentLocations();
      
      // Remove if already exists
      locations.removeWhere((loc) => 
        loc.latitude == location.latitude && 
        loc.longitude == location.longitude
      );
      
      // Add new location at start
      locations.insert(0, location);
      
      // Keep only latest 3
      while (locations.length > _maxRecentLocations) {
        locations.removeLast();
      }
      
      // Save as JSON strings
      await _storage.write(_recentLocationsKey, 
        locations.map((loc) => jsonEncode(loc.toJson())).toList()
      );
    } catch (e) {
      debugPrint('Error saving recent location: $e');
    }
  }

  Future<void> clearRecentLocations() async {
    await _storage.remove(_recentLocationsKey);
  }
}

final recentLocationsStorage = RecentLocationsStorage();
