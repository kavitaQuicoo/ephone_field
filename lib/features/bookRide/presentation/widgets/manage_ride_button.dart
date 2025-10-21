import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';

class ManageRideButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ManageRideButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 0, bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: 0, // No elevation by default
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          hoverColor: Colors.grey[100], // Very subtle hover color
          splashColor: Colors.grey[200], // Light splash effect
          highlightColor: Colors.grey[50], // Almost invisible highlight
          onTap: onPressed ?? () {
            context.push(AppRoutes.manageRideScreen);
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Colors.transparent, // Make it transparent
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              title: Text(
                'Manage Ride',
                style: TextStyle(
                  color: Colors.grey[800],
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: Colors.grey[600],
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
