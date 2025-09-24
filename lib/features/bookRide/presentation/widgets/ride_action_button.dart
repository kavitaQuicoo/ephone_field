
import 'package:flutter/material.dart';

class RideActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const RideActionButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(double.infinity, 50),
      ),
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontSize: 18, color: Colors.white)),
    );
  }
}