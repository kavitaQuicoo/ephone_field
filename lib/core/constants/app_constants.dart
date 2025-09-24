class AppConstants {
  static const String appName = 'Quicoo User App';
  static const String roleID = '5';
  static const String appCode = 'UserAPP';
  static const String nextBillionKey = "b17b67cc051c4c02887c613690c91c9a";

  static bool isPdf(String url) {
    return url.toLowerCase().endsWith('.pdf');
  }
}
