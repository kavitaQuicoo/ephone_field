import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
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
    return Sizer(
      builder: (context, orientation, screenSize) {
        return MaterialApp.router(routerConfig: AppRouter.router);
      },
    );
  }
}
