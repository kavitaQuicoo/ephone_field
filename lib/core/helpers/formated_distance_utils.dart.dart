String formatDistance(String? distance) {
  if (distance == null || distance.isEmpty) return "";

  try {
    double d = double.parse(distance);

    if (d < 1000) {
      // Less than 1 km → show meters
      return "${d.toStringAsFixed(0)} M";
    } else if (d <= 99999) {
      // Between 1 km and 99.999 km → show km with 1 decimal
      return "${(d / 1000).toStringAsFixed(1)} KM";
    } else {
      // Greater than 99.999 km → show km rounded to integer
      return "${(d / 1000).round()} KM";
    }
  } catch (e) {
    return "";
  }
}
