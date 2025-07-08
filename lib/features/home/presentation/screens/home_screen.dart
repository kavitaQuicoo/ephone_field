import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/bottom_nav_bar.dart';
import 'package:quicoo_driver_app/features/home/presentation/bloc/cubit/geoloc_cubit.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isActive = false;

  static const CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );
  var isDialOpen = ValueNotifier<bool>(false);
  final getLocCubit = GeolocCubit()..getPermissions();
  late GoogleMapController _controller;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.menu),
        actions: [
          Assets.svg.notificationIcon.svg(),
          SizedBox(width: 2.w),
        ],
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "You’re ${isActive ? "Online" : "Offline"}",
              style: TextStyle(
                color: AppColors.grey_900,
                fontSize: 20.px,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 1.w),
            CupertinoSwitch(
              value: isActive,
              onChanged: (val) {
                setState(() {
                  isActive = val;
                });
              },
              activeTrackColor: AppColors.green_500,
              thumbColor: isActive ? AppColors.grey_900 : AppColors.grey_300,

              activeThumbImage: Assets.images.carIcon2.provider(),
              inactiveThumbImage: Assets.images.carIcon.provider(),
            ),
          ],
        ),
        bottom: isActive
            ? PreferredSize(
                preferredSize: Size.fromHeight(0),
                child: SizedBox.shrink(),
              )
            : PreferredSize(
                preferredSize: Size.fromHeight(6.0.h),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 3.w,
                    vertical: 0.5.h,
                  ),
                  height: 6.0.h,
                  color: AppColors.grey_100,
                  child: Row(
                    children: [
                      Assets.images.offlineModeLogo.image(),
                      SizedBox(width: 3.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "You’re Offline!",
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 16.px,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            "Go Online to start accepting Jobs",
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 16.px,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
      ),

      body: Stack(
        children: [
          BlocConsumer<GeolocCubit, GeolocState>(
            bloc: getLocCubit,
            listener: (context, state) {
              state.when(
                initial: () {},
                loading: () {},
                locationLoaded: (position) {
                  _controller.animateCamera(
                    CameraUpdate.newCameraPosition(
                      CameraPosition(
                        target: LatLng(position.latitude, position.longitude),
                        zoom: 15,
                      ),
                    ),
                  );
                },
                error: () {},
              );
            },
            builder: (context, state) {
              return GoogleMap(
                onMapCreated: (controller) => _controller = controller,
                mapType: MapType.terrain,
                initialCameraPosition: _kGooglePlex,
                compassEnabled: false,
                mapToolbarEnabled: false,
                myLocationButtonEnabled: false,
                myLocationEnabled: true,
              );
            },
          ),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            height: 20.h,
            width: 100.w,
            decoration: BoxDecoration(
              color: AppColors.grey_600,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(10.px),
                bottomRight: Radius.circular(10.px),
              ),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          padding: EdgeInsets.only(bottom: 0.5.h, right: 1.w),
                          height: 55.px,
                          width: 55.px,

                          child: CircularProgressIndicator(
                            value: 0.8,
                            strokeWidth: 2.w,
                            color: AppColors.green_500,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Row(
                          children: [
                            Assets.images.userProfile.image(
                              width: 50.px,
                              height: 50.px,
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(width: 2.w),
                    Column(
                      children: [
                        Text(
                          "Nicky Jonas",
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 20.px,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 2.w,
                            vertical: 0.5.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.orange_500,
                            borderRadius: BorderRadius.circular(10.px),
                          ),
                          child: Text(
                            "Duration: 08:30:52",
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 12.px,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Spacer(),
                    Column(
                      children: [
                        Text(
                          "\$259.90",
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 23.px,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "Earned Today",
                          style: TextStyle(
                            color: AppColors.grey_200,
                            fontSize: 12.px,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    buildShadedContainer(
                      width: 28.w,
                      height: 8.h,
                      color: AppColors.green_500,
                      borderColor: AppColors.green_300,
                      child: Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Today’s\nJobs",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12.px,
                                color: AppColors.black,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "5",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16.px,
                                    color: AppColors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    buildShadedContainer(
                      width: 28.w,
                      height: 8.h,
                      color: AppColors.purple_500,
                      borderColor: AppColors.purple_500,
                      child: Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Active\nJobs",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12.px,
                                color: AppColors.white,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "5",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16.px,
                                    color: AppColors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    buildShadedContainer(
                      width: 28.w,
                      height: 8.h,
                      color: AppColors.orange_500,
                      borderColor: AppColors.orange_500,
                      child: Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Scheduled\nJobs",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12.px,
                                color: AppColors.white,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "5",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16.px,
                                    color: AppColors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(bottom: 0, child: CustomBottomNavBar()),
          Positioned(
            bottom: 12.h,
            left: 3.w,
            right: 3.w,
            child: SizedBox(
              width: 100.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(50.px),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.health_and_safety, color: Colors.white),
                        Text(
                          "Safety is here",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),

                  Column(
                    children: [
                      SpeedDial(
                        overlayColor: AppColors.black,
                        backgroundColor: AppColors.black,
                        buttonSize: Size(50.px, 50.px),
                        activeBackgroundColor: AppColors.white,
                        activeForegroundColor: AppColors.black,
                        icon: Icons.add_rounded,
                        activeIcon: Icons.close_rounded,
                        foregroundColor: AppColors.green_500,
                        children: [
                          SpeedDialChild(
                            labelWidget: Container(
                              padding: EdgeInsets.symmetric(),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(50.px),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(width: 3.w),
                                  Text(
                                    "Go to Area",
                                    style: TextStyle(
                                      color: AppColors.black,
                                      fontSize: 12.px,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Container(
                                    padding: EdgeInsets.all(2.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 10,
                                          spreadRadius: 5,
                                          offset: const Offset(5, 5),
                                        ),
                                      ],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Assets.svg.location.svg(),
                                  ),
                                ],
                              ),
                            ),

                            backgroundColor: AppColors.white,

                            onLongPress: () =>
                                debugPrint('FIRST CHILD LONG PRESS'),
                          ),
                          SpeedDialChild(
                            labelWidget: Container(
                              padding: EdgeInsets.symmetric(),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(50.px),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(width: 3.w),
                                  Text(
                                    "Take a Break",
                                    style: TextStyle(
                                      color: AppColors.black,
                                      fontSize: 12.px,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Container(
                                    padding: EdgeInsets.all(2.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 10,
                                          spreadRadius: 5,
                                          offset: const Offset(5, 5),
                                        ),
                                      ],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Assets.svg.time.svg(),
                                  ),
                                ],
                              ),
                            ),

                            backgroundColor: AppColors.white,

                            onLongPress: () =>
                                debugPrint('FIRST CHILD LONG PRESS'),
                          ),
                          SpeedDialChild(
                            labelWidget: Container(
                              padding: EdgeInsets.symmetric(),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(50.px),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(width: 3.w),
                                  Text(
                                    "Achievement",
                                    style: TextStyle(
                                      color: AppColors.black,
                                      fontSize: 12.px,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Container(
                                    padding: EdgeInsets.all(2.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 10,
                                          spreadRadius: 5,
                                          offset: const Offset(5, 5),
                                        ),
                                      ],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Assets.svg.badge.svg(),
                                  ),
                                ],
                              ),
                            ),

                            backgroundColor: AppColors.white,

                            onLongPress: () =>
                                debugPrint('FIRST CHILD LONG PRESS'),
                          ),
                          SpeedDialChild(
                            labelWidget: Container(
                              padding: EdgeInsets.symmetric(),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(50.px),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(width: 3.w),
                                  Text(
                                    "Waybill",
                                    style: TextStyle(
                                      color: AppColors.black,
                                      fontSize: 12.px,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Container(
                                    padding: EdgeInsets.all(2.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 10,
                                          spreadRadius: 5,
                                          offset: const Offset(5, 5),
                                        ),
                                      ],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Assets.svg.receipt.svg(),
                                  ),
                                ],
                              ),
                            ),

                            backgroundColor: AppColors.white,

                            onLongPress: () =>
                                debugPrint('FIRST CHILD LONG PRESS'),
                          ),
                        ],
                        openCloseDial: isDialOpen,
                      ),

                      SizedBox(height: 2.h),
                      Container(
                        padding: EdgeInsets.all(10.px),
                        decoration: BoxDecoration(
                          color: AppColors.black,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.map_outlined,
                          size: 28.px,
                          color: AppColors.green_500,
                        ),
                      ),
                      SizedBox(height: 2.h),

                      InkWell(
                        onTap: () {
                          getLocCubit.getCurrentLocation();
                        },
                        child: Container(
                          padding: EdgeInsets.all(10.px),
                          decoration: BoxDecoration(
                            color: AppColors.black,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_on_outlined,
                            size: 28.px,
                            color: AppColors.green_500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Builds a container with a specified width, height, color, and border.
///
/// The container includes a child widget and is decorated with a border,
/// a specified border color, and a gradient overlay effect from top-left
/// to bottom-right.
///
/// Parameters:
/// - `width`: The width of the container.
/// - `height`: The height of the container.
/// - `color`: The background color of the container.
/// - `borderColor`: The color of the container's border.
/// - `child`: The widget to be displayed inside the container.

Widget buildShadedContainer({
  required double width,
  required double height,
  required Color color,
  required Color borderColor,
  required Widget child,
}) {
  return Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: borderColor),

      borderRadius: BorderRadius.circular(8.px),
    ),

    child: Stack(
      children: [
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            gradient: LinearGradient(
              colors: [AppColors.black.withAlpha(50), Colors.transparent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(8.px),
          ),
          child: child,
        ),
      ],
    ),
  );
}
