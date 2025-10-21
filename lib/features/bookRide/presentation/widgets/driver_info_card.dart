import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DriverInfoCard extends StatelessWidget {
  final String? firstName;
  final String? lastName;
  final String? profilePic;
  final double? rating;
  final VoidCallback? onChatTap;
  final VoidCallback? onCallTap;

  const DriverInfoCard({
    super.key,
    this.firstName,
    this.lastName,
    this.profilePic,
    this.rating,
    this.onChatTap,
    this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Driver Profile Picture
        ClipOval(
          child: profilePic != null && profilePic!.isNotEmpty
              ? Image.network(
                  profilePic!,
                  height: 40,
                  width: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Icon(Icons.person, size: 40, color: Colors.grey[400]),
                )
              : Image.asset(
                  'assets/images/user_profile.png',
                  height: 40,
                  width: 40,
                  fit: BoxFit.cover,
                ),
        ),

        const SizedBox(width: 12),

        // Name + Rating
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${firstName ?? ''} ${lastName ?? ''}',
              style: const TextStyle(
                fontFamily: 'Font/Family/Title',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                SvgPicture.asset('assets/svg/star.svg', width: 12, height: 12),
                const SizedBox(width: 4),
                Text(
                  rating?.toStringAsFixed(1) ?? '0.0',
                  style: const TextStyle(
                    fontFamily: 'Font/Family/Body',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),

        const Spacer(),

        // Chat & Call Buttons
        Row(
          children: [
            GestureDetector(
              onTap: onChatTap,
              child: Container(
                height: 36,
                width: 36,
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xffE9E9E9),
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset('assets/svg/chat.svg'),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onCallTap,
              child: Container(
                height: 36,
                width: 36,
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xffE9E9E9),
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/user_map_icons/call.png'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
