import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/servicepointers/emergency_contact_screen.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 53.h,
      decoration: BoxDecoration(color: AppColors.white),
      child: Column(
        children: [
          Container(
            color: Colors.red,
            width: 100.w,
            height: 10.h,
            child: Center(
              child: Text(
                "Welcome to the safety center.\nWe are here for your safety.",
                style: TextStyle(
                  fontSize: 18.px,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          ListTile(
            onTap: () {
              context.push(AppRoutes.emergencyScreen.withLeadingSlash());
            },
            leading: Assets.images.siren.image(width: 28.px, height: 28.px),
            title: Text(
              "000 Assistance",
              style: TextStyle(fontSize: 18.px, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              "Call 000 in the app and check your location information",
              style: TextStyle(fontSize: 14.px),
            ),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            onTap: () {
              showModalBottomSheet(
                context: context,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(10.px),
                  ),
                ),
                backgroundColor: Colors.white,
                builder: (context) => EmergencyContactScreen(),
              );
            },
            leading: Assets.images.tripShare.image(width: 28.px, height: 28.px),
            title: Text(
              "Trip Sharing",
              style: TextStyle(fontSize: 18.px, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              "Share your trip status with family and friends after trip starts",
              style: TextStyle(fontSize: 14.px),
            ),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: Assets.images.support.image(width: 28.px, height: 28.px),
            title: Text(
              "Quicoo Support",
              style: TextStyle(fontSize: 18.px, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              "Call us on our helpline number and get direct assistance from us",
              style: TextStyle(fontSize: 14.px),
            ),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            onTap: () =>
                context.push(AppRoutes.proofOfTripScreen.withLeadingSlash()),
            leading: Assets.images.proofOfTrip.image(
              width: 28.px,
              height: 28.px,
            ),
            title: Text(
              "Proof of Trip Status",
              style: TextStyle(fontSize: 18.px, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              "Show law enforcement your currentstatus.",
              style: TextStyle(fontSize: 14.px),
            ),
            trailing: Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
