class AppConstants {
  static const String appName = 'Quicoo User App';
  static const String roleID = '5';
  static const String appCode = 'UserAPP';
  static const String nextBillionKey = "506d1f7e365d4dcbbb908ac89ea83dbd";

  static bool isPdf(String url) {
    return url.toLowerCase().endsWith('.pdf');
  }
}
