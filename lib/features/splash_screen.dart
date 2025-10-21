import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/profile/providers/country_provider.dart';
import 'package:quicoo_driver_app/features/profile/providers/user_provider.dart';
import 'package:quicoo_driver_app/main.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _hasNavigated = false;
  bool _isError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDataOnce();
  }

  Future<void> _loadDataOnce() async {
    if (_hasNavigated) return;
    _hasNavigated = true;

    final authStorage = GetIt.I<IAuthLocalStorageService>();
    final token = authStorage.getAccessToken();
    final lastOnboardingScreen = authStorage.lastOnboardingScreen();

    debugPrint('🔑 Token: $token');
    debugPrint('🧭 Last Onboarding: $lastOnboardingScreen');
    if (token == null) {
      _safeNavigate(AppRoutes.onboarding);
      return;
    }

    try {
      final isValid = await APIService.instance.validateToken(token);
      if (!isValid) {
        await authStorage.clearToken();
        APIService.instance.setAccessToken(null);
        MyApp.restartApp(context);
        return;
      }
    } catch (e) {
      await authStorage.clearToken();
      APIService.instance.setAccessToken(null);
      MyApp.restartApp(context);
      return;
    }

    APIService.instance.setAccessToken(token);

    try {
      await ref.read(countryProvider.notifier).fetchCountries();
      final userNotifier = ref.read(userProfileProvider.notifier);
      await userNotifier.fetchUser();

      if (mounted) {
        if (lastOnboardingScreen != null) {
          _safeNavigate(lastOnboardingScreen.withLeadingSlash());
          return;
        } else {
          if (mounted) {
            _safeNavigate(AppRoutes.dashboard.withLeadingSlash());
            return;
          }
        }
      }

    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _errorMessage = e.toString();
        _hasNavigated = false;
      });
    }
  }

  /// ✅ Safe navigation to prevent "setState during build" errors
  void _safeNavigate(String route) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(route.withLeadingSlash());
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isError) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _errorMessage ?? "Unable to fetch data",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.lightRed, fontSize: 16.px),
              ),
              SizedBox(height: 2.h),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isError = false;
                  });
                  _loadDataOnce();
                },
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Quicoo User',
              style: TextStyle(
                fontSize: 28.px,
                fontWeight: FontWeight.bold,
                color: AppColors.grey_500,
              ),
            ),
            SizedBox(height: 2.h),
            const CircularProgressIndicator(color: AppColors.black),
          ],
        ),
      ),
    );
  }
}
