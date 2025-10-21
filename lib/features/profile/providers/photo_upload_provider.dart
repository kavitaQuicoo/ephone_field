import 'dart:io';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:quicoo_driver_app/service/remote_data/user_profile_api.dart';

class PhotoUploadController {
  final userProfileApi = UserProfileApi();

  Future<ApiResponse> uploadPhoto(CameraDevice cameraType) async {

    try {
      
      final picker = ImagePicker();

      // Open camera safely
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: cameraType,
      );
      if (pickedFile == null) {
        return ApiResponse(responseCode: 400, message: "No image selected");
      }

      final File originalFile = File(pickedFile.path);
      final File fixedImage = await _processImage(originalFile);

      // Prepare form data for upload
      final formData = FormData.fromMap({
        'mediaSection': 'PictureUser',
        'picture': await MultipartFile.fromFile(
          fixedImage.path,
          filename: path.basename(fixedImage.path),
        ),
      });

      debugPrint("✅ Image ready for upload: ${fixedImage.path}");
      final result = await userProfileApi.uploadProfilePicture(formData);
      print("======>upload result ${result.message}");
      if (result.responseCode == 200) {
        Fluttertoast.showToast(
          msg: result.message ?? 'Failed to upload profile photo',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      } else {
        Fluttertoast.showToast(
          msg: result.message ?? 'Failed to upload profile photo',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      return ApiResponse(
        responseCode: result.responseCode,
        data: result.data,
        message: result.message,
      );
      // return "Image processed successfully (upload disabled)";
    } catch (e, st) {
      Fluttertoast.showToast(
        msg: e.toString() ?? 'Failed to upload profile photo',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      debugPrint('❌ Error processing/uploading photo: $e\n$st');
      return ApiResponse(responseCode: 500, message: e.toString());
    }
  }

  /// 🧠 Fix orientation, crop to square, resize if needed, keep high quality
  Future<File> _processImage(File file) async {

    final bytes = await file.readAsBytes();
    img.Image? original = img.decodeImage(bytes);
    if (original == null) throw Exception("Invalid image");

    // ✅ Auto fix orientation
    original = img.bakeOrientation(original);

    // ✅ Crop to square (center)
    final int side = original.width < original.height
        ? original.width
        : original.height;

    final cropped = img.copyCrop(
      original,
      x: (original.width - side) ~/ 2,
      y: (original.height - side) ~/ 2,
      width: side,
      height: side,
    );

    // ✅ Resize only if larger than 1280x1280
    img.Image finalImage;
    if (cropped.width > 1280 || cropped.height > 1280) {
      finalImage = img.copyResize(
        cropped,
        width: 1280,
        height: 1280,
        interpolation: img.Interpolation.average,
      );
      debugPrint("📏 Image resized to 1280x1280");
    } else {
      finalImage = cropped;
      debugPrint("📏 Image smaller than 1280x1280, keeping original size");
    }

    // ✅ Save with high JPEG quality
    final tempDir = await getTemporaryDirectory();
    final targetPath = path.join(tempDir.path, 'profile_photo_final.jpg');

    final jpgBytes = img.encodeJpg(finalImage, quality: 100);
    final resizedFile = await File(targetPath).writeAsBytes(jpgBytes);

    // ✅ Reduce quality only if file size > 5MB
    const maxSize = 5 * 1024 * 1024;
    final fileSize = await resizedFile.length();
    if (fileSize > maxSize) {
      debugPrint(
        "⚠️ File > 5MB (${fileSize / 1024 / 1024} MB), reducing JPEG quality to 90...",
      );
      final smallerBytes = img.encodeJpg(finalImage, quality: 90);
      await resizedFile.writeAsBytes(smallerBytes, flush: true);
    }

    debugPrint(
      "📦 Final image size: ${(await resizedFile.length()) / 1024 / 1024} MB",
    );

    return resizedFile;
  }
}

final photoUploadControllerProvider = Provider<PhotoUploadController>((ref) {
  return PhotoUploadController();
});

final cameraTypeProvider = StateProvider<CameraDevice>((ref) {
  return CameraDevice.front; // default camera
});
