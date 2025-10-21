import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';
import 'package:latlong2/latlong.dart' as latNew;
import 'package:quicoo_driver_app/core/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/service/remote_data/next_billion_api.dart';

import 'package:quicoo_driver_app/state/exmple_state.dart';
import 'package:quicoo_driver_app/features/auth/otp_cubit/otp_cubit.dart';
import 'package:quicoo_driver_app/features/profile/profile_cubit/profile_cubit.dart';
import 'package:quicoo_driver_app/state/onboarding_state/onboarding_state.dart';
import 'package:sizer/sizer.dart';
import 'injection_container.dart' as ij;
import 'package:provider/provider.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Stripe.publishableKey =
      'pk_test_51PcklHIQBHnerF9y1LfmOTTzjwhEPVVIa8xMGMUYg0yhSh0PaUvSIA4yTWXMcV0VMrksgPElSYBDJauOeCcVpaMX00VdGamWHD';
  await Stripe.instance.applySettings();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await GetStorage.init();


  await ij.init();
  await ij.sl.allReady();

  // Create a ProviderContainer and register it in GetIt for global access
  final providerContainer = ProviderContainer();
  GetIt.I.registerSingleton<ProviderContainer>(providerContainer);

  runApp(
    // Wrap your app with ProviderScope
    ProviderScope(
      parent: providerContainer,
      child: MyApp(initialLocation: AppRoutes.splash),
    ),
  );
}

class MyApp extends StatefulWidget {
  final String initialLocation;
  const MyApp({super.key, required this.initialLocation});

  static void restartApp(BuildContext context) {
    context.findAncestorStateOfType<_MyAppState>()!.restartApp();
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Key appRestartKey = UniqueKey();
  late NextBillionApi nextBillionApi;
  final pickupLocation = latNew.LatLng(-37.807952, 144.956714);
  final dropLocation = latNew.LatLng(-37.712159, 145.077621);
  final waypoints = [
    latNew.LatLng(-37.760000, 144.990000), // optional
    latNew.LatLng(-37.740000, 145.020000), // optional
  ];

  void restartApp() {
    setState(() {
      appRestartKey = UniqueKey();
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    nextBillionApi = NextBillionApi();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: appRestartKey,
      child: MultiProvider(
        providers: [
        
          StateContainerProvider(
            create: (_) => ExmpleState(ij.sl()),
            lazy: false,
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => OtpCubit(ij.sl(), ij.sl())),
            BlocProvider(create: (_) => ProfileCubit(ij.sl())),
          ],
          child: Sizer(
            builder: (context, orientation, screenSize) {
              return SafeArea(
                top: false,
                bottom: true,
                // child: MaterialApp(
                //   home: UserRideMap(
                //     pickupLocation: pickupLocation,
                //     dropLocation: dropLocation,
                //     waypoints: waypoints,
                //     nextBillionApi: nextBillionApi,
                //   ),
                // ),
                child: MaterialApp.router(
                  key: navigatorKey,
                  theme: AppTheme.lightTheme,
                  routerConfig: AppRouter.router(widget.initialLocation),
                  debugShowCheckedModeBanner: false,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
