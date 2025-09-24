import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/main.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: TextButton(
        onPressed: () {
          GetIt.I<IAuthLocalStorageService>().clearToken();
          GetIt.I<IAuthLocalStorageService>().clearLastOnboardingScreen();
          APIService.instance.setAccessToken(null);
          MyApp.restartApp(context);
        },
        child: Text("Logout"),
      ),
    );
  }
}
