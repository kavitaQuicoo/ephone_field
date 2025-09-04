import 'package:flutter/material.dart';



enum OptionArrowDirection { none, down, forward }

class OptionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isSelected;
  final double width;
  final double height;
  final OptionArrowDirection arrowDirection;

  const OptionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isSelected = false,
    this.width = 120,
    this.height = 34,
    this.arrowDirection = OptionArrowDirection.none, // default: no arrow
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor =
        isSelected ? Colors.white : const Color(0xFF212121);

    IconData? arrowIcon;
    switch (arrowDirection) {
      case OptionArrowDirection.down:
        arrowIcon = Icons.arrow_drop_down_outlined;
        break;
      case OptionArrowDirection.forward:
        arrowIcon = Icons.arrow_forward_ios;
        break;
      case OptionArrowDirection.none:
        arrowIcon = null;
        break;
    }

    return SizedBox(
      width: width,
      height: height,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: isSelected
              ? Colors.black
              : const Color(0xFFF1F1F1),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          side: BorderSide.none,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: "SF UI Display",
                fontWeight: FontWeight.w500,
                fontSize: 12,
                height: 1.25,
                color: textColor,
              ),
            ),
            if (arrowIcon != null) ...[
              const SizedBox(width: 4),
              Icon(arrowIcon, size: 14, color: textColor),
            ]
          ],
        ),
      ),
    );
  }
}

