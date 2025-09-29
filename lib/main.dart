import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quicoo_driver_app/core/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';

import 'package:quicoo_driver_app/state/country_app_state/country_app_state.dart';

import 'package:quicoo_driver_app/state/exmple_state.dart';
import 'package:quicoo_driver_app/features/auth/otp_cubit/otp_cubit.dart';
import 'package:quicoo_driver_app/features/profile/profile_cubit/profile_cubit.dart';
import 'package:quicoo_driver_app/state/user_app_state/user_app_state.dart';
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

  await ij.init();
  await ij.sl.allReady();

  runApp(const ProviderScope(child: MyApp(initialLocation: AppRoutes.splash)));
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

  void restartApp() {
    setState(() {
      appRestartKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: appRestartKey,
      child: MultiProvider(
        providers: [
          StateContainerProvider(
            create: (_) => CountryAppState(ij.sl()),
            lazy: false,
          ),
          StateContainerProvider(
            create: (_) => UserAppState(ij.sl()),
            lazy: false,
          ),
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
