import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/figma_sizer.dart';

class AppStyles {
  // Colors
  static const Color primary = Colors.black;
  static const Color accent = Colors.limeAccent;
  static Color borderLight = Colors.grey.shade200;
  static Color textLight = Color(0xFF6A6A6A);

  // Text Styles
  static TextStyle titleLarge = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: FigmaSizer.w(22),
    fontWeight: FontWeight.w700,
    color: primary,
  );
  static TextStyle title = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: FigmaSizer.w(16),
    fontWeight: FontWeight.w500,
    color: textLight,
    overflow: TextOverflow.ellipsis,
  );
  static TextStyle hintStyle = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: FigmaSizer.w(19),
    fontWeight: FontWeight.w500,
    color: textLight,
  );
  static TextStyle iconTextStyle = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: primary,
  );
  static const TextStyle heading1 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: primary,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: primary,
  );

  static const TextStyle bodyText1 = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: primary,
  );

  static const TextStyle bodyText2 = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: primary,
  );

  static TextStyle subtitleText = TextStyle(fontSize: 14, color: textLight);

  static TextStyle smallText = TextStyle(fontSize: 12, color: primary);

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: accent,
  );

  static const TextStyle locationTitle = TextStyle(
    fontFamily: "Font/Family/Title",
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.25, // 125% line height
    letterSpacing: 0,
    color: Colors.black,
  );

  static const TextStyle locationSubtitle = TextStyle(
    fontFamily: "Font/Family/Title",
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.25,
    letterSpacing: 0,
    color: Colors.grey,
  );

  // Card Styles
  static BoxDecoration cardDecoration({bool isSelected = false}) =>
      BoxDecoration(
        border: Border.all(color: isSelected ? primary : borderLight, width: 2),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: isSelected ? [defaultShadow] : null,
      );

  // Container Styles
  static BoxDecoration bottomSheetDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.2), // shadow color
        offset: const Offset(0, -3), // negative Y for top shadow
        blurRadius: 10, // soft blur
        spreadRadius: 1,
      ),
    ],
  );

  static BoxDecoration chipDecoration = BoxDecoration(
    color: borderLight,
    borderRadius: BorderRadius.circular(8),
  );

  static BoxDecoration dragHandleDecoration = BoxDecoration(
    color: Colors.grey[400],
    borderRadius: BorderRadius.circular(12),
  );

  // Button Styles
  static ButtonStyle primaryButton = ButtonStyle(
    textStyle: MaterialStateProperty.all(
      const TextStyle(
        fontFamily: 'SF UI Display',
        fontWeight: FontWeight.w600,
        fontSize: 19,
        height: 1.4,
        letterSpacing: 0,
      ),
    ),

    backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
      if (states.contains(MaterialState.disabled)) {
        return primary.withOpacity(0.5); // 👈 Disabled background
      }
      return primary; // Normal background
    }),
    foregroundColor: MaterialStateProperty.resolveWith<Color>((states) {
      if (states.contains(MaterialState.disabled)) {
        return Colors.black; // 👈 Disabled text color
      }
      return Color(0xFFBFFA39); // Normal text color
    }),
    minimumSize: MaterialStateProperty.all(const Size(double.infinity, 50)),
    shape: MaterialStateProperty.all(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );

  // Shadow
  static BoxShadow defaultShadow = BoxShadow(
    color: Colors.black.withOpacity(0.15),
    blurRadius: 10,
    spreadRadius: 2,
    offset: const Offset(0, 4),
  );

  // Padding
  static const EdgeInsets screenPadding = EdgeInsets.all(16.0);
  static const EdgeInsets cardPadding = EdgeInsets.all(12.0);
  static const EdgeInsets buttonRowPadding = EdgeInsets.symmetric(
    horizontal: 8.0,
  );

  // Spacing
  static const double defaultSpacing = 16.0;
  static const double smallSpacing = 8.0;
  static const double tinySpacing = 4.0;
}
