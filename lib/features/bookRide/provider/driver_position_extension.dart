// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:quicoo_driver_app/features/bookRide/provider/driver_position_provider.dart';

// // Extension to help with updating driver location
// extension DriverLocationProviderExtension on AutoDisposeNotifierProvider<DriverLatestLocationNotifier, AsyncValue<DriverLocation>> {
//   // Add a method to update driver location
//   void updateDriverLocation(Ref ref, String driverGuid, double latitude, double longitude) {
//     final provider = driverLatestLocationProvider(driverGuid);
    
//     // Create a new DriverLocation with the updated coordinates
//     final newLocation = DriverLocation(
//       location: LatLng(latitude, longitude),
//       status: "online",
//       eta: 3,
//       timestamp: DateTime.now(),
//     );
    
//     // Refresh the provider with new data
//     ref.refresh(provider);
    
//     // You might need to adjust this part based on your actual implementation
//     ref.read(provider.notifier).update((_) => AsyncData(newLocation));
//   }
// }
