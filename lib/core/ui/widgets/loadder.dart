import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';

class Loadder extends StatelessWidget {
  const Loadder({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: CircularProgressIndicator(color: AppColors.black));
  }
}
