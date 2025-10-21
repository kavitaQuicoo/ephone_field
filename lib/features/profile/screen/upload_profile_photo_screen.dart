import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/profile/providers/photo_upload_provider.dart';
import 'package:quicoo_driver_app/features/profile/providers/user_provider.dart';

import 'package:sizer/sizer.dart';

class UploadProfilePhotoScreen extends ConsumerStatefulWidget {
  const UploadProfilePhotoScreen({super.key});

  @override
  ConsumerState<UploadProfilePhotoScreen> createState() =>
      _UploadProfilePhotoScreenState();
}

class _UploadProfilePhotoScreenState
    extends ConsumerState<UploadProfilePhotoScreen> {
  // Add timestamp for cache busting
  final ValueNotifier<int> _imageTimestamp = ValueNotifier(
    DateTime.now().millisecondsSinceEpoch,
  );
  bool _isPhotoUploaded = false;

  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    GetIt.I<IAuthLocalStorageService>().saveLastOnboardingScreen(
      AppRoutes.uploadProfilePicture,
    );
  }

  @override
  void dispose() {
    _imageTimestamp.dispose();
    super.dispose();
  }

  void _showUploadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // User cannot dismiss
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFF212121)),
              SizedBox(height: 15),
              Text(
                'Uploading photo...',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF212121),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // To dismiss:
  void _hideUploadingDialog() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _imageTimestamp,
      builder: (context, timestamp, _) {
        final user = ref.watch(userProfileProvider);

        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AppColors.grey_500),
              onPressed: () {
                debugPrint('👈 Back button pressed');

                final authStorage = GetIt.I<IAuthLocalStorageService>();
                final bool? getSkip = authStorage.getSkip();

                print('Retrieved getSkip value: $getSkip');
                // Otherwise, go to SetUpdateProfileScreen
                context.go(
                  AppRoutes.setUpdateProfileScreen.withLeadingSlash(),
                  extra: getSkip,
                );
              },
            ),
            title: Text(
              "Profile Photo",
              style: TextStyle(
                color: AppColors.grey_500,
                fontSize: 24.px,
                fontWeight: FontWeight.w700,
              ),
            ),
            automaticallyImplyLeading: false, // ensures leading is always used
          ),

          body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  user != null && (user.profilePic?.isNotEmpty ?? false)
                      ? Container(
                          width: 150,
                          height: 150,
                          margin: EdgeInsets.only(top: 2.h),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFAFAFA),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.hardEdge,
                          child: Image.network(
                            user.profilePic!, // show as is (backend URL)
                            fit: BoxFit.cover, // fills the circle properly
                            width: 150,
                            height: 150,
                            errorBuilder: (context, error, stackTrace) {
                              print("❌ Error loading profile image: $error");
                              return Container(
                                color: Colors.grey[200],
                                child: Icon(
                                  Icons.person,
                                  size: 70,
                                  color: Colors.grey[400],
                                ),
                              );
                            },
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: progress.expectedTotalBytes != null
                                      ? progress.cumulativeBytesLoaded /
                                            progress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                          ),
                        )
                      : Container(
                          width: 150,
                          height: 150,
                          margin: EdgeInsets.only(top: 2.h),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFF5F5F5),
                          ),
                          child: Icon(
                            Icons.person,
                            size: 70,
                            color: Colors.grey[400],
                          ),
                        ),

                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Text(
                        "Upload Your Profile Photo",
                        style: TextStyle(
                          fontSize: 20.px,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Spacer(),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "Your profile photo helps people recognize you. Please note that once you submit your profile photo it cannot be changed.",
                    style: TextStyle(
                      fontSize: 12.px,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "1. Show your face and shoulder\n2. Face the camera directly with your eyes and mouth clearly visible.\n3. Plain Background with good lighting\n4. No hats or sunglasses\n5. Make sure the photo is well lit, free of glare, and in focus.\n6. No photos of a photo, filters, or alterations.",
                  ),
                  Spacer(),
                  InkWell(
                    onTap: () async {
                      debugPrint('👆 Upload photo button tapped');

                      if (!await Permission.camera.isGranted) {
                        debugPrint('📷 Requesting camera permission...');
                        PermissionStatus status = await Permission.camera
                            .request();
                        debugPrint('📷 Camera permission status: $status');
                        if (status == PermissionStatus.granted) {
                          // ✅ Permission granted, proceed to open the camera
                          print('Camera permission granted');
                        } else if (status == PermissionStatus.denied) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Camera permission denied',
                                style: TextStyle(color: AppColors.green_500),
                              ),
                              backgroundColor: AppColors.grey_500,
                            ),
                          );
                          print('Camera permission denied');
                          return;
                        } else if (status ==
                            PermissionStatus.permanentlyDenied) {
                          // ❌ User permanently denied, open app settings
                          print('Camera permission permanently denied');
                          await openAppSettings();
                          return;
                        } else {
                          // ❌ Handle other statuses like restricted (iOS)
                          print('Camera permission status: $status');
                        }
                      }
                      WidgetsBinding.instance.addPostFrameCallback((_) async {
                        await _handlePhotoUpload();
                      });
                    },
                    borderRadius: BorderRadius.circular(44.px),
                    child: Container(
                      height: 6.h,
                      width: 95.w,
                      decoration: BoxDecoration(
                        color: AppColors.grey_500,
                        borderRadius: BorderRadius.circular(44.px),
                      ),
                      child: Center(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.camera_alt_rounded,
                              color: AppColors.green_500,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              user != null && user.profilePic!.isNotEmpty
                                  ? "Update Photo"
                                  : "Take Photo",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22.px,
                                fontWeight: FontWeight.w500,
                                color: AppColors.green_500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handlePhotoUpload() async {
    if (_isUploading || !mounted) return;
    _isUploading = true;

    try {
      if (!mounted) return;
      _showUploadingDialog();

      final controller = ref.read(photoUploadControllerProvider);
      final cameraType = ref.read(cameraTypeProvider);

      final result = await controller.uploadPhoto(cameraType);

      if (!mounted) return;

      if (result.responseCode == 200) {
        debugPrint('✅ Upload successful, waiting for profile refresh');

        await ref.refresh(userProfileProvider.notifier).fetchUser();

        await Future.delayed(const Duration(milliseconds: 500));

        if (!mounted) return;
        setState(() {
          _isPhotoUploaded = true;
          _imageTimestamp.value = DateTime.now().millisecondsSinceEpoch;
        });

        debugPrint('✅ Profile refreshed and UI updated');
        _hideUploadingDialog();
      } else {
        _hideUploadingDialog();
      }
    } catch (e) {
      debugPrint('❌ Error in upload flow: $e');
      if (mounted) {
        _hideUploadingDialog();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }
}
