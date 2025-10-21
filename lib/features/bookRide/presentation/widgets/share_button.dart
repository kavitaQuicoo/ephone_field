import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';

class ShareRideButton extends StatelessWidget {

  const ShareRideButton({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Handle share ride details action
      },
      child:Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          children: [
            Text(
              'Share Ride Details',
              style: TextStyle(
                fontFamily: 'SF UI Display', // make sure added in pubspec.yaml
                fontWeight: FontWeight.w500, // 500 = Medium
                fontStyle: FontStyle.normal, // Medium is weight
                fontSize: 16,
                height:
                    14 /
                    16, // line-height: 14px (Flutter height = lineHeight/fontSize)
                letterSpacing: 0.0,
                color: const Color(
                  0xFF369FD9,
                ), // text color, assuming white for contrast
              ),
            ),
            SizedBox(width: 8),
            SvgPicture.asset(AppSvgs.share, width: 16, height: 16),
          ],
        ),
      ),
    );
  }
}
