import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class UploadProofIdentityScreen extends StatelessWidget {
  const UploadProofIdentityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        surfaceTintColor: AppColors.white,
        title: Text(
          "Proof of Identity",
          style: TextStyle(
            color: AppColors.grey_500,
            fontSize: 24.px,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            context.pop();
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.grey_200,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Assets.images.proofIdentity.image()),
            SizedBox(height: 2.h),
            Text(
              "Type of Identification Proof",
              style: TextStyle(fontSize: 20.px, fontWeight: FontWeight.w600),
            ),
            Text(
              "To verify your identity, upload one of the following valid documents. Ensure all corners are visible, and the document is legible",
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
            RichText(
              text: TextSpan(
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 12.px,
                  height: 1.5,
                ),
                children: [
                  TextSpan(text: 'Accepted Documents:\n'),
                  TextSpan(text: '• Australian Passport\n'),
                  TextSpan(text: '• Birth Certificate\n'),
                  TextSpan(text: '• Certificate of Australian Citizenship\n'),
                  TextSpan(text: '• Immigration Status Card\n'),
                  TextSpan(
                    text: '• International Passport (photo page only)\n\n',
                  ),
                  TextSpan(
                    text: 'Important Notes:\n',
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                    text:
                        '1. Ensure the uploaded document is valid and not expired.\n',
                  ),
                  TextSpan(
                    text:
                        '2. The document must include your full name, date of birth,\n    and a visible photo.\n',
                  ),
                  TextSpan(
                    text:
                        '3. Driver’s licenses are not accepted as proof of identity.',
                  ),
                ],
              ),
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
    );
  }
}
