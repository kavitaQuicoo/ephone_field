import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';

class LocationBar extends StatelessWidget {
  final String location;
  final VoidCallback? onTap;

  const LocationBar({
    Key? key,
    required this.location,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: AppStyles.locationBarDecoration,
        child: Row(
          children: [
            const Icon(Icons.location_on_outlined, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                "Whre to?",
                style: AppStyles.locationText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
