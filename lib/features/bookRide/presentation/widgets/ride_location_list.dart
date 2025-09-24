import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';

class RideLocationList extends StatelessWidget {
  final List<RideLocation> locations;

  const RideLocationList({super.key, required this.locations});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      child: Column(
        children: List.generate(locations.length, (index) {
          final showLine = index != locations.length - 1;
          return RideLocationItem(
            location: locations[index],
            showLine: showLine,
          );
        }),
      ),
    );
  }
}

class RideLocation {
  final IconData icon;
  final String title;
  final String subtitle;
  final String distance;

  const RideLocation({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.distance,
  });
}

class RideLocationItem extends StatelessWidget {
  final RideLocation location;
  final bool showLine;

  const RideLocationItem({
    super.key,
    required this.location,
    required this.showLine,
  });

  Color _getDotColor(int index, int total) {
    if (index == 0) return Colors.green;
    if (index == total - 1) return Colors.red;
    return Colors.orange;
  }

  String? _getStopNumber(int index, int total) {
    if (index == 0 || index == total - 1) return null;
    return index.toString();
  }

  @override
  Widget build(BuildContext context) {
    // Find index and total from parent list
    final parent = context.findAncestorWidgetOfExactType<RideLocationList>();
    final locations = parent?.locations ?? [];
    final index = locations.indexOf(location);
    final total = locations.length;

    final dotColor = _getDotColor(index, total);
    final stopNumber = _getStopNumber(index, total);

    return Row(
      children: [
        SizedBox(
          width: 24,
          child: Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
                child: stopNumber != null
                    ? Center(
                        child: Text(
                          stopNumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : SizedBox(),
              ),
              if (showLine)
                Container(width: 2, height: 50, color: Colors.grey[300]),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(child: LocationDetails(location: location)),
      ],
    );
  }
}

class LocationDetails extends StatelessWidget {
  final RideLocation location;

  const LocationDetails({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    final distanceStr = location.distance.toString() ?? "0.0";
    final distanceInt = int.tryParse(distanceStr) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                location.title + "$distanceInt",
                style: AppStyles.bodyText1,
              ),
            ),
            if (distanceStr != "0.0")
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: AppStyles.chipDecoration,
                child: Text(
                  "${distanceInt / 1000} km",
                  style: AppStyles.smallText,
                ),
              ),
          ],
        ),
        SizedBox(height: AppStyles.tinySpacing),
        Text(location.subtitle, style: AppStyles.bodyText2),
      ],
    );
  }
}
