import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';
import 'package:stepper_list_view/stepper_list_view.dart';

class RouteStepper extends StatelessWidget {
  final List<CoordinateInfo> coordinates;
  final bool showDistance;
  final String time;

  final EdgeInsetsGeometry padding;

  const RouteStepper({
    super.key,
    required this.coordinates,
    this.showDistance = true,
    this.padding = const EdgeInsets.all(0.0),
    this.time = "0",
  });

  @override
  Widget build(BuildContext context) {
    final List<StepperItemData> stepperData = [];

    for (int i = 0; i < coordinates.length; i++) {
      final coord = coordinates[i];
      stepperData.add(
        StepperItemData(
          id: 'step_$i',
          content: {
            'title': coord.label ?? 'Point ${i + 1}',
            'address': coord.address,
            'color': _getColor(i, coordinates.length),
            'number': (i > 0 && i < coordinates.length - 1)
                ? '$i'
                : null, // Stops only
            'distance': coord.distance.toString(),
          },
        ),
      );
    }

    return Padding(
      padding: padding,
      child: StepperListView(
        stepperData: stepperData,
        showStepperInLast: false,
        physics: const BouncingScrollPhysics(),
        shrinkWrap: true,

        stepAvatar: (_, data) {
          final stepData = data as StepperItemData;
          final color = stepData.content['color'] as Color;
          final number = stepData.content['number'];

          return PreferredSize(
            preferredSize: const Size(12, 12),
            child: Center(
              child: Container(
                margin: const EdgeInsets.only(top: 4, bottom: 7),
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
          final distance = stepData.content['distance'];

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + Address
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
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
                  distance != '0' &&
                  distance != '0.0')
                LocationDistanceWidget(distance: distance),
              if (showDistance &&
                  (distance == null || distance == '0' || distance == '0.0'))
                const SizedBox(width: 63, height: 21),
              if (stepData.content['reachedAt'] != null)
                LocationDistanceWidget(
                  distance: _formatTime(stepData.content['reachedAt']),
                ),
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

  String _formatTime(dynamic reachedAt) {
    try {
      // Parse the date string
      final DateTime dateTimeUtc = DateTime.parse(reachedAt.toString());

      // Convert to local time
      final DateTime localTime = dateTimeUtc.toLocal();

      // Format to "hh:mm a" (e.g., 10:08 AM)
      return DateFormat('hh:mm a').format(localTime);
    } catch (e) {
      return ''; // return empty if parsing fails
    }
  }

  Color _getColor(int index, int total) {
    if (index == 0) return Colors.green; // Pickup
    if (index == total - 1) return Colors.red; // Destination
    return Colors.orange; // Stops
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
          "${double.tryParse(distance) != null ? (double.parse(distance) / 1000).toStringAsFixed(2) : distance} Km",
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
