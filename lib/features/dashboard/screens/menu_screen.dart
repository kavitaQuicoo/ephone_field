import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/my_activity_screen.dart';
import 'package:quicoo_driver_app/features/profile/providers/user_provider.dart';
import 'package:quicoo_driver_app/main.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider);
    final double avatarSize = 56.px;
    return SizedBox(
      height: 100.h,
      width: 60.w,
      child: ListView(
        physics: ClampingScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 20.h,
            width: 60.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.green_500, AppColors.green_200],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 3.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(width: 4.0.w),

                  // --- Avatar ---
                  GestureDetector(
                    onTap: () {
                      context.pop();
                      context.pushNamed(
                        AppRoutes.setUpdateProfileScreen,
                        extra: false,
                      );
                    },
                    child: CircleAvatar(
                      radius: avatarSize / 2,
                      backgroundColor: Colors.transparent,
                      child:
                          user?.profilePic != null &&
                              user!.profilePic!.isNotEmpty
                          ? ClipOval(
                              child: Image.network(
                                user.profilePic!,
                                width: avatarSize,
                                height: avatarSize,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(
                                      Icons.person,
                                      size: avatarSize / 2,
                                      color: AppColors.black,
                                    ),
                              ),
                            )
                          : CircleAvatar(
                              radius: avatarSize / 2,
                              backgroundColor: AppColors.white,
                              child: Icon(
                                Icons.person,
                                size: avatarSize / 2,
                                color: AppColors.black,
                              ),
                            ),
                    ),
                  ),

                  SizedBox(width: 1.0.w),

                  // --- Name + Rating ---
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Name ---
                        Padding(
                          padding: const EdgeInsets.only(right: 20,left: 5),
                          child: Text(
                            user?.firstName == "null" ||
                                    user!.firstName!.isEmpty
                                ? "Guest"
                                : "${user.firstName} ${user.lastName ?? ''}",
                            softWrap: true,
                            overflow: TextOverflow.visible,
                            style: TextStyle(
                              color: AppColors.black,
                              fontSize: 16.px,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        SizedBox(height: 4),

                        // --- Rating Row ---
                        if (user?.rating != null && user!.rating! > 0)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 24,
                                color: Colors.amber,
                              ),
                              SizedBox(width: 4),
                              Text(
                                "${(user.rating! / 20).toStringAsFixed(1)} Stars",
                                style: TextStyle(
                                  color: AppColors.black,
                                  fontSize: 16.px,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.star_border,
                                size: 24,
                                color: Colors.grey,
                              ),
                              SizedBox(width: 4),
                              Text(
                                "0.0 Stars",
                                style: TextStyle(
                                  color: AppColors.black,
                                  fontSize: 16.px,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          ExpansionTile(
            onExpansionChanged: (value) {},

            // backgroundColor: AppColors.purple_50,
            title: Text(
              "General",
              style: TextStyle(
                color: AppColors.grey_900,
                fontSize: 16.px,
                fontWeight: FontWeight.w600,
              ),
            ),
            children: [
              ListTile(
                onTap: () {
                  context.pop();
                  context.pushNamed(MyActivityScreen.routeName);
                },
                leading: Container(
                  width: 35.px,
                  decoration: BoxDecoration(
                    color: AppColors.purple_100,
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: Icon(Icons.route, size: 25.px)),
                ),
                title: Text(
                  "My Activity",
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          ExpansionTile(
            // backgroundColor: AppColors.lightRed,
            title: Text(
              "Help",
              style: TextStyle(
                color: AppColors.grey_900,
                fontSize: 16.px,
                fontWeight: FontWeight.w600,
              ),
            ),
            children: [
              // ListTile(
              //   leading: Container(
              //     width: 35.px,
              //     decoration: BoxDecoration(
              //       color: AppColors.redIcon.withOpacity(0.1),
              //       shape: BoxShape.circle,
              //     ),
              //     child: Center(
              //       child: Icon(
              //         Icons.support_agent_rounded,
              //         color: AppColors.redIcon,
              //         size: 25.px,
              //       ),
              //     ),
              //   ),
              //   title: Text(
              //     "Help Center",
              //     style: TextStyle(
              //       color: AppColors.black,
              //       fontSize: 16.px,
              //       fontWeight: FontWeight.w500,
              //     ),
              //   ),
              // ),
              ListTile(
                onTap: () async {
                  context.pop();

                  final url = Uri.parse('https://quicoo.com/privacy-policy');
                  if (!await launchUrl(
                    url,
                    mode: LaunchMode.inAppBrowserView,
                  )) {
                    throw 'Could not launch $url';
                  }
                },
                leading: Container(
                  width: 35.px,
                  decoration: BoxDecoration(
                    color: AppColors.redIcon.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.policy_rounded,
                      color: AppColors.redIcon,
                      size: 25.px,
                    ),
                  ),
                ),
                title: Text(
                  "Privacy Policy",
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ListTile(
                onTap: () async {
                  context.pop();

                  final url = Uri.parse('https://quicoo.com/terms-condition');
                  if (!await launchUrl(
                    url,
                    mode: LaunchMode.inAppBrowserView,
                  )) {
                    throw 'Could not launch $url';
                  }
                },
                leading: Container(
                  width: 35.px,
                  decoration: BoxDecoration(
                    color: AppColors.redIcon.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.assignment,
                      color: AppColors.redIcon,
                      size: 25.px,
                    ),
                  ),
                ),
                title: Text(
                  "Terms and Conditions",
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 16.px,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // ListTile(
              //   leading: Container(
              //     width: 35.px,
              //     decoration: BoxDecoration(
              //       color: AppColors.redIcon.withOpacity(0.1),
              //       shape: BoxShape.circle,
              //     ),
              //     child: Center(
              //       child: Icon(
              //         Icons.chat_rounded,
              //         color: AppColors.redIcon,
              //         size: 25.px,
              //       ),
              //     ),
              //   ),
              //   title: Text(
              //     "Live Chat",
              //     style: TextStyle(
              //       color: AppColors.black,
              //       fontSize: 16.px,
              //       fontWeight: FontWeight.w500,
              //     ),
              //   ),
              // ),
              // ListTile(
              //   leading: Container(
              //     width: 35.px,
              //     decoration: BoxDecoration(
              //       color: AppColors.redIcon.withOpacity(0.1),
              //       shape: BoxShape.circle,
              //     ),
              //     child: Center(
              //       child: Icon(
              //         Icons.drive_eta,
              //         color: AppColors.redIcon,
              //         size: 25.px,
              //       ),
              //     ),
              //   ),
              //   title: Text(
              //     "Earn by driving or delivering",
              //     style: TextStyle(
              //       color: AppColors.black,
              //       fontSize: 16.px,
              //       fontWeight: FontWeight.w500,
              //     ),
              //   ),
              // ),
            ],
          ),
          ListTile(
            onTap: () {
              GetIt.I<IAuthLocalStorageService>().clearToken();
              APIService.instance.setAccessToken(null);
              MyApp.restartApp(context);
            },
            // leading: Container(
            //   width: 35.px,
            //   decoration: BoxDecoration(shape: BoxShape.circle),
            //   child: Center(child: Icon(Icons.logout)),
            // ),
            title: Text(
              "Logout",
              style: TextStyle(
                color: AppColors.black,
                fontSize: 16.px,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(height: 10.h),
        ],
      ),
    );
  }
}
