import 'package:flutter/material.dart';

class CurrentLocationContainer extends StatelessWidget {
  const CurrentLocationContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Color(0xFF212121),
        border: Border.all(
          color: Color(0xFFFAFAFA),
          style: BorderStyle.solid,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(51, 85, 51, 0.15),
            offset: Offset(0, 4.16),
            blurRadius: 5.55,
          ),
        ],
        shape: BoxShape.circle, // Ellipse
      ),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      ),
    );
  }
}