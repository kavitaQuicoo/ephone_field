import 'package:flutter/material.dart';

class CustomDivider extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final double opacity;

  const CustomDivider({
    Key? key,
    this.width = 375,
    this.height = 4,
    this.color = const Color(0xFFE9E9E9), // #E9E9E9
    this.opacity = 1.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: width,
        height: height,
        color: color,
      ),
    );
  }
}
