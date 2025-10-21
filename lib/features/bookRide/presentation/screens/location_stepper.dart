import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/helpers/formated_distance_utils.dart.dart';
import 'package:stepper_list_view/stepper_list_view.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';

class LocationStepper extends StatelessWidget {
  final SelectedLocationsState locationsState;
  final bool showDistance;
  final EdgeInsetsGeometry padding;

  const LocationStepper({
    super.key,
    required this.locationsState,
    this.showDistance = true,
    this.padding = const EdgeInsets.all(0.0), // 👈 default but can override
  });

  @override
  Widget build(BuildContext context) {
    final List<StepperItemData> stepperData = [];
    double cumulativeDistance = 0;

    // Pickup
    if (locationsState.pickup != null) {
      final pickupDistance =
          double.tryParse(locationsState.pickup!.distance ?? '0') ?? 0;
      cumulativeDistance += pickupDistance;
      stepperData.add(
        StepperItemData(
          id: 'pickup',
          content: {
            'title': locationsState.pickup!.name,
            'address': locationsState.pickup!.address ?? '',
            'color': Colors.green,
            'number': null,
            'distance': cumulativeDistance.toString(),
          },
        ),
      );
    }

    // Stops
    for (int i = 0; i < locationsState.stops.length; i++) {
      final stop = locationsState.stops[i];
      final stopDistance = double.tryParse(stop.distance ?? '0') ?? 0;
      cumulativeDistance += stopDistance;
      stepperData.add(
        StepperItemData(
          id: 'stop_$i',
          content: {
            'title': stop.name,
            'address': stop.address ?? '',
            'color': Colors.orange,
            'number': '${i + 1}',
            'distance': cumulativeDistance.toString(),
          },
        ),
      );
    }

    // Destination
    if (locationsState.destination != null) {
      final destDistance =
          double.tryParse(locationsState.destination!.distance ?? '0') ?? 0;
      cumulativeDistance += destDistance;
      stepperData.add(
        StepperItemData(
          id: 'destination',
          content: {
            'title': locationsState.destination!.name,
            'address': locationsState.destination!.address ?? '',
            'color': Colors.red,
            'number': null,
            'distance': cumulativeDistance.toString(),
          },
        ),
      );
    }

    return Padding(
      padding: padding,
      child: StepperListView(
        stepperData: stepperData,
        showStepperInLast: false, // 👈 last line will not be drawn
        physics: const BouncingScrollPhysics(),
        shrinkWrap: true, // 👈 dynamic height as per content

        stepAvatar: (_, data) {
          final stepData = data as StepperItemData;
          final color = stepData.content['color'] as Color;
          final number = stepData.content['number'];

          return PreferredSize(
            preferredSize: const Size(12, 12),
            child: Center(
              child: Container(
                margin: EdgeInsets.only(top: 4, bottom: 7),
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: number != null
                    ? Text(
                        number,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              ),
            ),
          );
        },

        stepWidget: (_, __) => const PreferredSize(
          preferredSize: Size.fromWidth(0),
          child: SizedBox.shrink(),
        ),

        stepContentWidget: (_, data) {
          final stepData = data as StepperItemData;
          final title = stepData.content['title'] ?? '';
          final address = stepData.content['address'] ?? '';
          final distance = stepData.content['distance'] ?? '';

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + Address
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Color(0xff212121),
                        ),
                      ),
                      if (address.isNotEmpty)
                        Text(
                          address,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xff6A6A6A),
                          ),
                        ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              // Distance
              if (showDistance &&
                  distance != null &&
                  distance.isNotEmpty &&
                  distance != '0' &&
                  distance != '0.0')
                LocationDistanceWidget(distance: distance),
              if (showDistance &&
                  (distance == null ||
                      distance.isEmpty ||
                      distance == '0' ||
                      distance == '0.0'))
                const SizedBox(width: 63, height: 21),
            ],
          );
        },

        stepperThemeData: StepperThemeData(
          lineColor: Colors.grey.shade400,
          lineWidth: 2,
        ),
      ),
    );
  }
}

class LocationDistanceWidget extends StatelessWidget {
  final String distance;
  const LocationDistanceWidget({super.key, required this.distance});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 63,
      height: 21,
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFEBEDF0),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Center(
        child: Text(
          "${formatDistance(distance)}",
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
            color: Color(0xff212121),
          ),
        ),
      ),
    );
  }
}
