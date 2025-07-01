import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadDriverAccScreen extends StatelessWidget {
  const UploadDriverAccScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "Driver Accreditation",
          style: TextStyle(
            color: AppColors.grey_500,
            fontSize: 24.px,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            context.goNamed(AppRoutes.completeYourProfile);
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.grey_200,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Assets.images.driverAcc.image()),
              SizedBox(height: 4.h),
              Text(
                "Driver Accreditation",
                style: TextStyle(fontSize: 20.px, fontWeight: FontWeight.w600),
              ),
              Text(
                "Driver Accreditation (DA) is a mandatory requirement for all independent contractors partnering with Quicoo in Victoria. It ensures that drivers meet the safety and legal standards necessary for providing professional passenger services. The accreditation is issued by Safe Transport Victoria (STV) and is a critical step in ensuring compliance with state regulations.",
                style: TextStyle(fontSize: 12.px, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 1.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.grey_50.withAlpha(80),
                  borderRadius: BorderRadius.circular(10.px),
                ),
                child: Center(child: Assets.svg.uploadFile.svg()),
              ),
              SizedBox(height: 2.h),
              Text(
                "Driver Accreditation Expiry",
                style: TextStyle(fontSize: 14.px, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 1.h),
              IgnorePointer(
                child: TextFormField(
                  decoration: InputDecoration(
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 3.w),
                      child: Assets.svg.calender.svg(fit: BoxFit.fitWidth),
                    ),
                    suffixIconConstraints: BoxConstraints(minWidth: 6.w),
                    constraints: BoxConstraints(maxHeight: 40.px),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 0.6.h,
                      horizontal: 3.w,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(40.sp),
                      borderSide: BorderSide(color: AppColors.grey_50),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(40.sp),
                      borderSide: BorderSide(color: AppColors.grey_50),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(40.sp),
                      borderSide: BorderSide(color: AppColors.grey_50),
                    ),
                    hintText: 'Mention your license expiry',
                    hintStyle: TextStyle(color: AppColors.grey_50),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Why is Driver Accreditation Required?",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "• Safety Compliance: Demonstrates that you meet the highest standards of safety and professionalism.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "• Legal Requirement: Victoria state laws mandate Driver Accreditation for all commercial passenger vehicle operators.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "• Passenger Trust: Ensures passengers feel confident and secure with accredited drivers.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  SizedBox(height: 1.h),
                  Text(
                    "How to Obtain Driver Accreditation",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 12.px,
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(
                          text:
                              "1. Apply Online: Submit your application through the official Safe Transport Victoria platform. ",
                          style: TextStyle(
                            fontSize: 12.px,
                            color: AppColors.grey_700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: "Apply Here",
                          style: TextStyle(
                            fontSize: 12.px,
                            color: AppColors.orange_500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "2. Medical Assessment: If required by STV, undergo a medical examination to confirm fitness to drive.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "3. Access Your DA: Once approved, download your DA certificate by creating a User Portal account or check your status on the Public Register.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    "What You Need to Provide",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "• Personal Details: Full Name, Date of Birth, and Contact Information.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "• Driving Credentials: Current Driver’s Licence and its details.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "• Medical Clearance: If applicable, a report confirming your fitness to operate a passenger vehicle.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              InkWell(
                borderRadius: BorderRadius.circular(44.px),
                child: Container(
                  height: 6.h,
                  width: 95.w,
                  decoration: BoxDecoration(
                    color: AppColors.grey_500,
                    borderRadius: BorderRadius.circular(44.px),
                  ),
                  child: Center(
                    child: Text(
                      "Submit",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22.px,
                        fontWeight: FontWeight.w500,
                        color: AppColors.green_500,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
            ],
          ),
        ),
      ),
    );
  }
}
