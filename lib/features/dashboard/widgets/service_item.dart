import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';

class ServiceItem extends StatelessWidget {
  final String title;
  final String mainIconPath;
  final VoidCallback? onTap;

  const ServiceItem({
    Key? key,
    required this.title,
    required this.mainIconPath,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image at top
            Image.asset(
              mainIconPath,
              width: 48,
              height: 48,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 4),

            // Title below image
            SizedBox(
              width: 60,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppStyles.serviceLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
