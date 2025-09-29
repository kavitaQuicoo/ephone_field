import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';

enum OptionArrowDirection { none, down, forward }

class OptionButton extends StatelessWidget {
  final String icon;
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
    this.width = double.infinity,
    this.height = 34,
    this.arrowDirection = OptionArrowDirection.none, // default: no arrow
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor = const Color.fromARGB(255, 74, 58, 58);

    IconData? arrowIcon;
    switch (arrowDirection) {
      case OptionArrowDirection.down:
        arrowIcon = Icons.keyboard_arrow_down;
        break;
      case OptionArrowDirection.forward:
        arrowIcon = Icons.arrow_forward_ios;
        break;
      case OptionArrowDirection.none:
        arrowIcon = null;
        break;
    }

    return IntrinsicWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: SizedBox(
          height: height,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFF1F1F1),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              side: BorderSide.none,
            ),
            onPressed: onPressed,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  icon,
                  width: 14,
                  height: 14,
                  color: textColor,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(label, style: AppStyles.iconTextStyle)),
                if (arrowIcon != null) ...[
                  const SizedBox(width: 4),
                  Icon(arrowIcon, size: 14, color: textColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OptionButton2 extends StatelessWidget {
  final String? icon;
  final String label;
  final VoidCallback onPressed;
  final bool isSelected;
  final double width;
  final double height;
  final OptionArrowDirection arrowDirection;
  final bool showDividerLeft;
  final bool showDividerRight;

  const OptionButton2({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isSelected = false,
    this.width = double.infinity,
    this.height = 34,
    this.arrowDirection = OptionArrowDirection.none,
    this.showDividerLeft = false,
    this.showDividerRight = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor = const Color.fromARGB(255, 74, 58, 58);

    IconData? arrowIcon;
    switch (arrowDirection) {
      case OptionArrowDirection.down:
        arrowIcon = Icons.keyboard_arrow_down;
        break;
      case OptionArrowDirection.forward:
        arrowIcon = Icons.arrow_forward_ios;
        break;
      case OptionArrowDirection.none:
        arrowIcon = null;
        break;
    }

    return IntrinsicWidth(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showDividerLeft)
              Container(
                width: 1,
                height: height * 0.65,
                color: Colors.grey.shade300,
              ),
            Expanded(
              child: SizedBox(
                height: height,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    side: BorderSide.none,
                    alignment: Alignment.center, // Ensure button content is centered
                  ),
                  onPressed: onPressed,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null)
                          SvgPicture.asset(
                            icon!,
                            width: 14,
                            height: 14,
                          ),
                        if (icon != null) const SizedBox(width: 6),
                        // Remove Expanded to prevent text from taking all available space
                        Text(
                          label,
                          style: AppStyles.iconTextStyle,
                          textAlign: TextAlign.center,
                        ),
                        if (arrowIcon != null) const SizedBox(width: 4),
                        if (arrowIcon != null)
                          Icon(arrowIcon, size: 14, color: textColor),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (showDividerRight)
              Container(
                width: 1,
                height: height * 0.65,
                color: Colors.grey.shade300,
              ),
          ],
        ),
      ),
    );
  }
}

