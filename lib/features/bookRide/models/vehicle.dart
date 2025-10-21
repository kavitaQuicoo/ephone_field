import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

/// --------------------- Vehicle Model ---------------------
class Vehicle {
  final String vehicleGuid;
  final String vehicleType;
  final String vehicleDesc;
  final String maxPassengers;
  final double baseFare;
  final int driversCount;
  final double estimatedFare;
  final double? distance; // Add distance property

  /// Entire nested fare breakdown
  final Map<String, dynamic> fareBreakdown;

  /// API-level timestamp
  final DateTime? localDateTime;

  /// Static totals from API
  static int totalRecords = 0;
  static double totalDistanceKm = 0.0;
  static int totalDistanceMeters = 0;
  static double totalDurationMin = 0.0;
  static int totalDurationSeconds = 0;

  Vehicle({
    required this.vehicleGuid,
    required this.vehicleType,
    required this.vehicleDesc,
    required this.maxPassengers,
    required this.baseFare,
    required this.driversCount,
    required this.estimatedFare,
    this.distance, // Add to constructor
    required this.fareBreakdown,
    this.localDateTime,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json, {DateTime? dt}) {
    return Vehicle(
      vehicleGuid: json['vehicleGuid']?.toString() ?? '',
      vehicleType: json['vehicleType']?.toString() ?? '',
      vehicleDesc: json['vehicleDesc']?.toString() ?? '',
      maxPassengers: json['maxPassengers']?.toString() ?? '0',
      baseFare: (json['baseFare'] as num?)?.toDouble() ?? 0.0,
      driversCount: (json['driversCount'] as num?)?.toInt() ?? 0,
      estimatedFare: (json['estimatedFare'] as num?)?.toDouble() ?? 0.0,
      distance: (json['distance'] as num?)?.toDouble(), // Parse distance
      fareBreakdown: json['fareBreakdown'] != null
          ? Map<String, dynamic>.from(json['fareBreakdown'])
          : {},
      localDateTime: dt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicleGuid': vehicleGuid,
      'vehicleType': vehicleType,
      'vehicleDesc': vehicleDesc,
      'maxPassengers': maxPassengers,
      'baseFare': baseFare,
      'driversCount': driversCount,
      'estimatedFare': estimatedFare,
      'distance': distance, // Include in JSON
      'fareBreakdown': fareBreakdown,
      'localDateTime': localDateTime?.toIso8601String(),
    };
  }

  /// Update static totals
  static void updateTotalsFromJson(Map<String, dynamic> data) {
    totalRecords = (data['totalRecords'] as num?)?.toInt() ?? 0;
    totalDistanceKm = (data['distanceKm'] as num?)?.toDouble() ?? 0.0;
    totalDistanceMeters = (data['distanceMeters'] as num?)?.toInt() ?? 0;
    totalDurationMin = (data['durationMin'] as num?)?.toDouble() ?? 0.0;
    totalDurationSeconds = (data['durationSeconds'] as num?)?.toInt() ?? 0;
  }
}
