import 'package:sizer/sizer.dart';

class FigmaSizer {
  static const double _figmaDesignWidth = 375;
  static const double _figmaDesignHeight = 812;

  /// Convert Figma width in pixels to responsive width using Sizer
  static double w(double figmaWidth) {
    return (figmaWidth / _figmaDesignWidth) * 100.w;
  }

  /// Convert Figma height in pixels to responsive height using Sizer
  static double h(double figmaHeight) {
    return (figmaHeight / _figmaDesignHeight) * 100.h;
  }
}
