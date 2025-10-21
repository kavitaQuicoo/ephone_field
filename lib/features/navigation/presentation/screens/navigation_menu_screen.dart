import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:quicoo_driver_app/core/constants/app_images.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_addrees_screen.dart';

class NavigationMenuScreen extends StatelessWidget {
  const NavigationMenuScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.menuBackground,
      appBar: AppBar(
        backgroundColor: AppStyles.menuBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(AppImages.profileImage),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Nicky Jonas",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 16),
                            SizedBox(width: 4),
                            Text(
                              "4.7 Stars",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.black54),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Menu items
            _buildMenuItem(
              icon: Icons.directions_run,
              color: Colors.orange,
              title: "My Activity",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.notifications_outlined,
              color: Colors.blue,
              title: "Notifications",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.person_add_outlined,
              color: Colors.green,
              title: "Invite Friends",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.credit_card,
              color: Colors.purple,
              title: "Q-Pay & Payment Methods",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.local_offer_outlined,
              color: Colors.orange,
              title: "Promo",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.manage_accounts_outlined,
              color: Colors.blue,
              title: "Manage Account",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.language,
              color: Colors.green,
              title: "Language & Currency",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.help_outline,
              color: Colors.purple,
              title: "Help Center",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.car_rental,
              color: Colors.blue,
              title: "Earn by driving or delivering",
              onTap: () {},
            ),
            
            _buildMenuItem(
              icon: Icons.gavel_outlined,
              color: Colors.orange,
              title: "Legal & Policy",
              onTap: () {},
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMenuItem({
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: AppStyles.menuItemText,
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.black54),
      onTap: onTap,
    );
  }
}
