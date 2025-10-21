import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/constants/figma_sizer.dart';

class AppStyles {
  // Colors
  static const Color primaryBackground = Color(0xFFE8F5F6);
  static const Color serviceIconBackground = Color(0xFFE9F7EA);
  static const Color menuBackground = Color(0xFFF2FCFC);
  static const Color primaryTextColor = Color(0xFF333333);
  static const Color secondaryTextColor = Color(0xFF666666);
  static const Color cashbackBannerColor = Color(0xFFE9F7EA);
  static const Color notificationBadgeColor = Colors.red;
  static const Color newBadgeColor = Colors.blue;

  static TextStyle locationText = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w500, // 500 = Medium weight
    fontStyle: FontStyle.normal, // "Medium" in CSS is weight, not style
    fontSize: 14,
    height: 14 / 14, // line-height / font-size = 1.0
    letterSpacing: 0, // no extra spacing
    color: Color.fromRGBO(0, 0, 0, 0.8), // example dark gray, change if needed
  );

  static TextStyle appBarTitle = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: FigmaSizer.w(22),
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );

  // Text Styles
  static TextStyle titleLarge = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: FigmaSizer.w(22),
    fontWeight: FontWeight.w700,
    color: primaryTextColor,
  );
  static TextStyle title = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: FigmaSizer.w(16),
    fontWeight: FontWeight.w500,
    color: secondaryTextColor,
    overflow: TextOverflow.ellipsis,
  );
  static TextStyle hintStyle = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Colors.black54,
  );
  static TextStyle iconTextStyle = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );
  static const TextStyle heading1 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: primaryTextColor,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: primaryTextColor,
  );

  static const TextStyle bodyText1 = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static const TextStyle bodyText2 = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: primaryTextColor,
  );

  static TextStyle subtitleText = TextStyle(
    fontSize: 14,
    color: secondaryTextColor,
  );

  static TextStyle smallText = TextStyle(fontSize: 12, color: primaryTextColor);

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.limeAccent,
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

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static const TextStyle menuItemText = TextStyle(
    fontFamily: 'SF UI Display',
    fontWeight: FontWeight.w500, // Medium
    fontSize: 14,
    height: 14 / 14, // line-height / font-size = 1.0
    letterSpacing: 0,
    color: Color(0xFF4D4D4D),
  );

  static const TextStyle ratingText = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.black,
  );

  static const TextStyle serviceLabel = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 11, // Reduced font size
    height: 1.1, // Tighter line height
    fontWeight: FontWeight.w500,
    color: primaryTextColor,
  );

  static const TextStyle cashbackTitle = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static const TextStyle userName = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: primaryTextColor,
  );

  static const TextStyle userRating = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: primaryTextColor,
  );

  static const TextStyle badgeText = TextStyle(
    fontFamily: "SF UI Display",
    fontSize: 8,
    fontWeight: FontWeight.w500,
    color: Colors.white,
  );

  // Decorations
  static BoxDecoration serviceItemDecoration = BoxDecoration(
    color: serviceIconBackground,
    borderRadius: BorderRadius.circular(10),
  );

  static BoxDecoration locationBarDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
  );

  static BoxDecoration cashbackBannerDecoration = BoxDecoration(
    color: cashbackBannerColor,
    borderRadius: BorderRadius.circular(12),
  );

  static BoxDecoration badgeDecoration = BoxDecoration(
    color: newBadgeColor,
    borderRadius: BorderRadius.circular(10),
  );

  // Card Styles
  static BoxDecoration cardDecoration({bool isSelected = false}) =>
      BoxDecoration(
        border: Border.all(
          color: isSelected ? primaryTextColor : Colors.grey.shade200,
          width: 2,
        ),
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
    color: Colors.grey.shade200,
    borderRadius: BorderRadius.circular(8),
  );

  static BoxDecoration dragHandleDecoration = BoxDecoration(
    color: Colors.grey[400],
    borderRadius: BorderRadius.circular(12),
  );
static ButtonStyle primaryButton = ButtonStyle(
  // Text style
  textStyle: MaterialStateProperty.all(
    const TextStyle(
      fontFamily: 'SF UI Display',
      fontWeight: FontWeight.w600,
      fontSize: 23, // As per Figma
      letterSpacing: 0,
    ),
  ),

  // Background color
  backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
    if (states.contains(MaterialState.disabled)) {
      return const Color(0xFFF1F1F1); // Disabled background
    }
    return const Color(0xFF212121); // Active background
  }),

  // Text color
  foregroundColor: MaterialStateProperty.resolveWith<Color>((states) {
    if (states.contains(MaterialState.disabled)) {
      return const Color(0xFF999999); // Disabled text color
    }
    return const Color(0xffBFFA39); // Active text color
  }),

  // Full width & height
  minimumSize: MaterialStateProperty.all(const Size(double.infinity, 50)),
  shape: MaterialStateProperty.all(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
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
