import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/constants/app_images.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/current_location_provider.dart';
import 'package:quicoo_driver_app/features/dashboard/modal/service_modal.dart';
import 'package:quicoo_driver_app/features/dashboard/screens/menu_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/widgets/cashback_banner.dart';
import 'package:quicoo_driver_app/features/dashboard/widgets/location_bar.dart';
import 'package:quicoo_driver_app/features/dashboard/widgets/service_grid.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // Save last onboarding screen
    GetIt.I<IAuthLocalStorageService>()
        .saveLastOnboardingScreen(AppRoutes.dashboard);

    // Trigger location update
    ref.read(locationProvider.notifier).updateCurrentLocation();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the location provider
    final locAsync = ref.watch(locationProvider);

    // Extract current location safely
    final locState = locAsync.value;
    final displayName = locState?.locationName ??
        "Esplanade, Semaphore, SA, 5019"; // fallback

    // Ride services list
    final List<ServiceListModel> rideServices = [
      ServiceListModel(
        title: 'Book Ride',
        iconPath: AppImages.bookRideIcon,
        route: AppRoutes.rideLocationScreen,
        onTap: () {
          context.push(AppRoutes.rideLocationScreen.withLeadingSlash());
        },
      ),
      ServiceListModel(
        title: 'Q-Hire',
        iconPath: AppImages.qHireIcon,
        onTap: () => debugPrint('Q-Hire tapped'),
      ),
      ServiceListModel(
        title: 'Corporate Ride',
        iconPath: AppImages.corporateRideIcon,
        onTap: () => debugPrint('Corporate Ride tapped'),
      ),
      ServiceListModel(
        iconPath: AppImages.quickDeliveriesIcon,
        title: 'Quick Deliveries',
        onTap: () => debugPrint('Quick Deliveries tapped'),
      ),
      ServiceListModel(
        iconPath: AppImages.bookRideIcon,
        title: 'Book For Someone',
        onTap: () => debugPrint('Book For Someone tapped'),
      ),
      ServiceListModel(
        iconPath: AppImages.scheduleRideIcon,
        title: 'Schedule Ride',
        onTap: () => debugPrint('Schedule Ride tapped'),
      ),
      ServiceListModel(
        iconPath: AppImages.airportRideIcon,
        title: 'Airport Ride',
        onTap: () => debugPrint('Airport Ride tapped'),
      ),
    ];

    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(child: MenuScreen()),
      backgroundColor: Colors.white,
      appBar: null, // custom header in body
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gradient header
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white,
                    Color.fromRGBO(134, 234, 255, 0.5),
                    Color(0xFFC0FFCB),
                  ],
                  stops: [0.0, 0.3894, 0.8287],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              width: double.infinity,
              height: 289,
              child: Column(
                children: [
                  SafeArea(
                    child: Container(
                      height: kToolbarHeight,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.menu, color: Colors.black87),
                            onPressed: () {
                              _scaffoldKey.currentState?.openDrawer();
                            },
                          ),
                          Text(
                            "Quicoo",
                            style: AppStyles.appBarTitle,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Location bar
                  LocationBar(
                    onTap: () => context.push(
                      AppRoutes.rideLocationScreen.withLeadingSlash(),
                    ),
                    location: displayName,
                  ),

                  const CashbackBanner(),
                  const Spacer(),
                ],
              ),
            ),

            // Section title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Text("Quicoo Rides", style: AppStyles.sectionTitle),
            ),

            // Services grid
            ServiceGrid(services: rideServices),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
