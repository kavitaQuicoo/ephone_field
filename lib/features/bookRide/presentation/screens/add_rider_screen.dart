import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/ride_options_provider.dart';
import 'package:sizer/sizer.dart';

class AddRiderScreen extends ConsumerStatefulWidget {
  const AddRiderScreen({super.key});

  @override
  ConsumerState<AddRiderScreen> createState() => _AddRiderScreenState();
}

class _AddRiderScreenState extends ConsumerState<AddRiderScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();

  InputDecoration _buildInputDecoration({
    required String label,
    required String hint,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40.sp),
        borderSide: BorderSide(color: AppColors.grey_100),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40.sp),
        borderSide: BorderSide(color: AppColors.grey_100),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40.sp),
        borderSide: BorderSide(color: AppColors.grey_100),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white ,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title:  Text(
          "Add Rider",
          style:AppStyles.titleLarge,
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "We won't save this contact to your address book.",
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontFamily: "SF UI Display",
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: firstNameController,
              decoration: _buildInputDecoration(
                label: "First Name",
                hint: "Charlotte",
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: lastNameController,
              decoration: _buildInputDecoration(
                label: "Last Name",
                hint: "Elizabeth",
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              decoration: _buildInputDecoration(
                label: "Phone Number",
                hint: "Your mobile number",
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset("assets/images/auth_flag.png", height: 24),
                      const SizedBox(width: 4),
                      const Text("+61"),
                    ],
                  ),
                ),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 8),
            const Text(
              "Quicoo keeps this number private from the driver.",
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
                fontFamily: "SF UI Display",
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () {
            final fullName =
                "${firstNameController.text} ${lastNameController.text}";
            ref
                .read(rideOptionsProvider.notifier)
                .updateRiderType("For $fullName");
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.limeAccent,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Next",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: "SF UI Display",
            ),
          ),
        ),
      ),
    );
  }
}
