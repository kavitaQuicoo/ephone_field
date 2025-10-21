import 'dart:ui';

class ServiceListModel {
  final String title;
  final String iconPath;
  final String? route; // GoRouter path
  final VoidCallback? onTap;

  ServiceListModel({
    required this.title,
    required this.iconPath,
    this.route,
    this.onTap,
  });
}
