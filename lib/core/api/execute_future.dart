import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:sizer/sizer.dart';

Future<T?> executeFuture<T extends Object?>({
  required Future<T?> Function() future,
  required BuildContext context,
  bool barrierDismissible = false,
  bool showLoadingOverlay = true, // Add this parameter
}) async {
  // If showLoadingOverlay is false, just execute the future without showing dialog
  if (!showLoadingOverlay) {
    return await future();
  }

  // Otherwise show the loading dialog
  return await showDialog(
    barrierDismissible: barrierDismissible,
    context: context,
    builder: (context) => _Content(future: future),
  );
}

class _Content<T extends Object?> extends StatefulWidget {
  const _Content({super.key, required this.future});

  final Future<T?> Function() future;

  @override
  State<_Content> createState() => _ExecuteFutureState();
}

class _ExecuteFutureState extends State<_Content> {
  ApiResponse? result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      result = await widget.future() as ApiResponse?;
      if (result == null && mounted) {
        context.pop();
      }
      if (result!.isSuccess && mounted) {
        context.pop(result);
      } else {
        if (mounted) {
          setState(() {});
          // Don't pop on failure - allow the calling code to handle this
          // We'll only show the error message
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 15),
        backgroundColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.only(
            right: 20,
            left: 20,
            top: 20,
            bottom: 10,
          ),
          child: result != null && !result!.isSuccess
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      result?.message ?? "Something went wrong",
                      style: TextStyle(
                        color: AppColors.orange_600,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 1.h),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.grey_500, // background color
                        foregroundColor:
                            AppColors.green_500, // text (and ripple) color
                      ),
                      onPressed: () {
                        context.pop();
                      },
                      child: Text("Ok"),
                    ),
                  ],
                )
              : SizedBox(
                  height: 16.h,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.black),
                  ),
                ),
        ),
      ),
    );
  }
}
