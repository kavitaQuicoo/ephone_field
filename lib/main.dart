import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/auth/presentation/cubit/get_country/get_countries_cubit.dart';
import 'package:quicoo_driver_app/features/auth/presentation/cubit/otp_cubit/otp_cubit.dart';
import 'package:sizer/sizer.dart';
import 'injection_container.dart' as ij;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ij.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ij.sl<OtpCubit>()),
        BlocProvider(create: (_) => ij.sl<GetCountriesCubit>()..getCountries()),
      ],
      child: Sizer(
        builder: (context, orientation, screenSize) {
          return MaterialApp.router(routerConfig: AppRouter.router);
        },
      ),
    );
  }
}
