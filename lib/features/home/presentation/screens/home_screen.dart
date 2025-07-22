import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/bottom_nav_bar.dart';
import 'package:quicoo_driver_app/features/home/presentation/bloc/cubit/geoloc/geoloc_cubit.dart';
import 'package:quicoo_driver_app/features/home/presentation/bloc/cubit/get_route/get_route_cubit.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/servicepointers/add_a_report_screen.dart';
import 'package:quicoo_driver_app/features/home/presentation/screens/servicepointers/safety_screen.dart';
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
    target: LatLng(-37.8136, 144.9631),
    zoom: 14.4746,
  );
  var isDialOpen = ValueNotifier<bool>(false);
  final getLocCubit = GeolocCubit()..getPermissions();
  final getRouteCubit = GetRouteCubit();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<WeightedLatLng> heatmapPoints = [
    WeightedLatLng(LatLng(-37.72813, 145.217099), weight: 0.32),
    WeightedLatLng(LatLng(-38.091018, 145.155375), weight: 0.73),
    WeightedLatLng(LatLng(-37.646634, 144.959586), weight: 0.35),
    WeightedLatLng(LatLng(-37.93493, 145.271607), weight: 0.61),
    WeightedLatLng(LatLng(-37.70041, 145.209174), weight: 0.89),
    WeightedLatLng(LatLng(-37.877028, 145.170706), weight: 0.45),
    WeightedLatLng(LatLng(-37.774214, 144.900818), weight: 0.36),
    WeightedLatLng(LatLng(-38.032372, 144.752083), weight: 0.23),
    WeightedLatLng(LatLng(-38.019149, 145.106665), weight: 0.86),
    WeightedLatLng(LatLng(-38.076208, 144.963422), weight: 0.78),
    WeightedLatLng(LatLng(-38.00482, 145.124406), weight: 0.68),
    WeightedLatLng(LatLng(-37.78003, 145.174343), weight: 0.44),
    WeightedLatLng(LatLng(-37.841748, 144.841759), weight: 0.54),
    WeightedLatLng(LatLng(-37.709211, 144.900503), weight: 0.81),
    WeightedLatLng(LatLng(-37.851109, 144.640656), weight: 0.6),
    WeightedLatLng(LatLng(-37.826611, 144.944694), weight: 0.28),
    WeightedLatLng(LatLng(-37.908191, 145.215491), weight: 0.67),
    WeightedLatLng(LatLng(-38.059005, 145.271888), weight: 0.4),
    WeightedLatLng(LatLng(-37.81976, 145.002615), weight: 0.91),
    WeightedLatLng(LatLng(-38.072747, 145.27117), weight: 0.27),
    WeightedLatLng(LatLng(-37.735681, 144.800857), weight: 0.74),
    WeightedLatLng(LatLng(-38.000487, 145.063384), weight: 0.59),
    WeightedLatLng(LatLng(-37.933979, 144.902216), weight: 0.87),
    WeightedLatLng(LatLng(-37.910999, 144.895847), weight: 0.66),
    WeightedLatLng(LatLng(-38.073888, 145.110307), weight: 0.88),
    WeightedLatLng(LatLng(-37.636353, 144.90635), weight: 0.93),
    WeightedLatLng(LatLng(-37.644999, 145.136587), weight: 0.71),
    WeightedLatLng(LatLng(-37.735223, 144.997524), weight: 0.76),
    WeightedLatLng(LatLng(-38.099774, 144.771282), weight: 0.56),
    WeightedLatLng(LatLng(-37.906284, 144.916895), weight: 0.89),
    WeightedLatLng(LatLng(-37.64093, 144.847737), weight: 0.57),
    WeightedLatLng(LatLng(-38.078565, 145.101439), weight: 0.48),
    WeightedLatLng(LatLng(-37.760914, 145.070227), weight: 0.47),
    WeightedLatLng(LatLng(-37.659412, 144.959118), weight: 0.33),
    WeightedLatLng(LatLng(-37.8012, 144.765123), weight: 0.37),
    WeightedLatLng(LatLng(-37.90056, 145.263528), weight: 0.62),
    WeightedLatLng(LatLng(-37.997049, 145.195843), weight: 0.52),
    WeightedLatLng(LatLng(-37.915385, 144.919616), weight: 0.65),
    WeightedLatLng(LatLng(-37.962969, 145.270674), weight: 0.83),
    WeightedLatLng(LatLng(-37.96287, 145.130356), weight: 0.92),
    WeightedLatLng(LatLng(-37.89994, 144.865897), weight: 0.79),
    WeightedLatLng(LatLng(-38.085299, 145.062098), weight: 0.55),
    WeightedLatLng(LatLng(-37.617193, 144.741938), weight: 0.26),
    WeightedLatLng(LatLng(-38.024346, 144.702865), weight: 0.3),
    WeightedLatLng(LatLng(-38.010402, 145.203367), weight: 0.35),
    WeightedLatLng(LatLng(-37.918786, 145.007398), weight: 0.77),
    WeightedLatLng(LatLng(-37.662661, 144.799601), weight: 0.41),
    WeightedLatLng(LatLng(-37.849755, 144.861767), weight: 0.34),
    WeightedLatLng(LatLng(-37.904119, 145.288394), weight: 0.31),
    WeightedLatLng(LatLng(-37.633501, 144.771929), weight: 0.49),
    WeightedLatLng(LatLng(-37.733269, 144.695731), weight: 0.29),
  ];
  late GoogleMapController _controller;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.menu),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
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
                preferredSize: Size.fromHeight(7.0.h),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 3.w,
                    vertical: 0.5.h,
                  ),
                  height: 7.0.h,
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
      drawer: Drawer(
        backgroundColor: AppColors.white,
        child: SizedBox(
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
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(width: 4.0.w),
                      Container(
                        width: 56.px,
                        height: 56.px,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.white,
                        ),
                        child: Icon(Icons.person, color: AppColors.black),
                      ),
                      SizedBox(width: 2.0.w),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Nicky Jonas ",
                            style: TextStyle(
                              color: AppColors.black,
                              fontSize: 16.px,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(Icons.star_rounded, size: 16.px),
                              Text(
                                "4.7 Stars",
                                style: TextStyle(
                                  color: AppColors.black,
                                  fontSize: 14.px,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.h),
                        ],
                      ),
                      Spacer(),
                    ],
                  ),
                ),
              ),
              ExpansionTile(
                onExpansionChanged: (value) {},
                backgroundColor: AppColors.purple_50,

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
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.purple_100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.person,
                          color: AppColors.purple_500,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Account",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.purple_100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.route,
                          color: AppColors.purple_500,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Evaluation",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.purple_100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.route,
                          color: AppColors.purple_500,
                          size: 25.px,
                        ),
                      ),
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
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.purple_100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.message_rounded,
                          color: AppColors.purple_500,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Notifications",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.purple_100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.timer,
                          color: AppColors.purple_500,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Driving Hours",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.purple_100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.receipt_rounded,
                          color: AppColors.purple_500,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Waybill",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.purple_100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.handshake_rounded,
                          color: AppColors.purple_500,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Trusted Contacts",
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
                backgroundColor: AppColors.lightBlue,
                title: Text(
                  "Payment",

                  style: TextStyle(
                    color: AppColors.grey_900,
                    fontSize: 16.px,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.blueIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.person,
                          color: AppColors.blueIcon,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Wallet",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.blueIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.monetization_on,
                          color: AppColors.blueIcon,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "My Earnings",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.blueIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.calculate_rounded,
                          color: AppColors.blueIcon,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Tax & Invoices",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.blueIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.card_membership,
                          color: AppColors.blueIcon,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Earning Style",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.blueIcon.withOpacity(0.1),

                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Assets.svg.badge.svg(
                          color: AppColors.blueIcon,
                          width: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Reward Progress",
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
                backgroundColor: AppColors.lightYellow,
                title: Text(
                  "Account Settings",
                  style: TextStyle(
                    color: AppColors.grey_900,
                    fontSize: 16.px,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.yellowIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Assets.svg.steering.svg(width: 25.px),
                      ),
                    ),
                    title: Text(
                      "Manage Service",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.yellowIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Assets.svg.documents.svg(width: 25.px),
                      ),
                    ),
                    title: Text(
                      "Documents",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.yellowIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Assets.svg.bankDetails.svg(width: 25.px),
                      ),
                    ),
                    title: Text(
                      "Bank Details",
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
                backgroundColor: AppColors.lightRed,
                title: Text(
                  "Help",
                  style: TextStyle(
                    color: AppColors.grey_900,
                    fontSize: 16.px,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.redIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.support_agent_rounded,
                          color: AppColors.redIcon,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Help Center",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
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
                      "Legal & Policy",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.redIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.chat_rounded,
                          color: AppColors.redIcon,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Live Chat",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 35.px,
                      decoration: BoxDecoration(
                        color: AppColors.redIcon.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.drive_eta,
                          color: AppColors.redIcon,
                          size: 25.px,
                        ),
                      ),
                    ),
                    title: Text(
                      "Earn by driving or delivering",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: 16.px,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
            ],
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
                  getRouteCubit.getRoute(
                    origin: PointLatLng(position.latitude, position.longitude),
                    destination: PointLatLng(-38.091018, 145.155375),
                  );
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
              return BlocBuilder<GetRouteCubit, GetRouteState>(
                bloc: getRouteCubit,
                builder: (context, getRouteState) {
                  return GoogleMap(
                    trafficEnabled: false,
                    onMapCreated: (controller) => _controller = controller,
                    mapType: MapType.terrain,
                    polylines: getRouteState.when(
                      initial: () => {},
                      loading: () => {},
                      route: (route) => {
                        Polyline(
                          width: 10,
                          color: Colors.blue,
                          consumeTapEvents: true,
                          onTap: () {},
                          polylineId: PolylineId("route"),
                          points: route.points
                              .map((e) => LatLng(e.latitude, e.longitude))
                              .toList(),
                        ),
                      },
                    ),
                    initialCameraPosition: _kGooglePlex,
                    heatmaps: {
                      Heatmap(
                        heatmapId: HeatmapId("melbourne_heatmap"),
                        data: heatmapPoints,
                        opacity: 0.3,
                        radius: HeatmapRadius.fromPixels(100),
                        gradient: const HeatmapGradient(<HeatmapGradientColor>[
                          HeatmapGradientColor(AppColors.orange_500, 0.2),
                          HeatmapGradientColor(AppColors.orange_500, 0.4),
                          HeatmapGradientColor(AppColors.orange_500, 0.6),
                          HeatmapGradientColor(AppColors.orange_500, 0.8),
                          HeatmapGradientColor(AppColors.orange_500, 1),
                        ]),
                      ),
                    },
                    compassEnabled: false,
                    mapToolbarEnabled: false,
                    myLocationButtonEnabled: false,

                    myLocationEnabled: true,
                  );
                },
              );
            },
          ),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            height: 22.h,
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
                  InkWell(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        clipBehavior: Clip.hardEdge,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(10.px),
                          ),
                        ),
                        builder: (context) => SafetyScreen(),
                      );
                    },

                    child: Container(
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
                            onTap: () {
                              context.push(
                                AppRoutes.goToArea.withLeadingSlash(),
                              );
                            },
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
                          ),
                          SpeedDialChild(
                            onTap: () => context.push(
                              AppRoutes.takeABreakScreen.withLeadingSlash(),
                            ),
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
                            onTap: () => context.push(
                              AppRoutes.waybillScreen.withLeadingSlash(),
                            ),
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
                      InkWell(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            clipBehavior: Clip.hardEdge,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(10.px),
                              ),
                            ),
                            builder: (context) => AddAReportScreen(),
                          );
                        },
                        child: Container(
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
