import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadProfilePhotoScreen extends StatelessWidget {
  const UploadProfilePhotoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          "Profile Photo",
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
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Assets.images.userProfile.image(),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Text(
                    "Upload Your Profile Photo",
                    style: TextStyle(
                      fontSize: 20.px,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Spacer(),
                ],
              ),
              SizedBox(height: 2.h),
              Text(
                "Your profile photo helps people recognize you. Please note that once you submit your profile photo it cannot be changed.",
                style: TextStyle(fontSize: 12.px, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 2.h),
              Text(
                "1. Show your face and shoulder\n2. Face the camera directly with your eyes and mouth clearly visible.\n3. Plain Background with good lighting\n4. No hats or sunglasses\n5. Make sure the photo is well lit, free of glare, and in focus.\n6. No photos of a photo, filters, or alterations.",
              ),
              Spacer(),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt_rounded,
                          color: AppColors.green_500,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          "Take Photo",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22.px,
                            fontWeight: FontWeight.w500,
                            color: AppColors.green_500,
                          ),
                        ),
                      ],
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
