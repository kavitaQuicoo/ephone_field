import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';

class MenuItem extends StatefulWidget {
  final String iconPath;
  final Color color;
  final String title;
  final VoidCallback? onTap;
  final IconData? fallbackIcon;

  const MenuItem({
    Key? key,
    required this.iconPath,
    required this.color,
    required this.title,
    this.onTap,
    this.fallbackIcon,
  }) : super(key: key);

  @override
  State<MenuItem> createState() => _MenuItemState();
}

class _MenuItemState extends State<MenuItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        if (mounted) setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (mounted) setState(() => _isHovered = false);
      },
      cursor: SystemMouseCursors.click, // show pointer on hover
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(vertical: 4), // spacing between items
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _isHovered
                ? widget.color.withOpacity(0.2) // more visible hover
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                widget.iconPath,
                height: 24,
                width: 24,
                placeholderBuilder: (context) =>
                    Icon(widget.fallbackIcon ?? Icons.circle, color: widget.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.title,
                  style: AppStyles.menuItemText.copyWith(
                    color: _isHovered ? widget.color : AppStyles.menuItemText.color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
