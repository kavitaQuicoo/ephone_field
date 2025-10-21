import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';

class ComingSoonScreen extends StatelessWidget {
  final String serviceName;

  const ComingSoonScreen({super.key, required this.serviceName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(serviceName),
        backgroundColor:AppColors.green_500,
      ),
      body: Center(
        child: Text(
          "Coming Soon",
          style: AppStyles.sectionTitle.copyWith(fontSize: 24),
        ),
      ),
    );
  }
}
