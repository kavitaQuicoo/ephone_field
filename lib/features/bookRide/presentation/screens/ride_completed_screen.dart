import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class RideCompletedScreen extends StatelessWidget {
  final Map<String, dynamic>? rideData;
  const RideCompletedScreen({Key? key, this.rideData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use rideData directly, do not refetch or poll
    final completedAt = rideData?['completedAt'] ?? '';
    final duration = rideData?['duration'] ?? '45'; // fallback for demo
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Reached Destination in $duration mins',
                      style: const TextStyle(
                        fontFamily: 'SF UI Display',
                        fontSize: 19, // font-size: 19px
                        fontWeight: FontWeight.w600, // Semibold = w600

                        letterSpacing: 0, // 0%
                        color: Colors.black, // black
                      ),
                      textAlign:
                          TextAlign.center, // vertical-align: middle ka approx
                      textHeightBehavior: TextHeightBehavior(
                        applyHeightToFirstAscent: false,
                        applyHeightToLastDescent: false,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SvgPicture.asset('assets/svg/car_end.svg'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Color(0xFFCCFF00),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Color(0xFFE2FDA4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Color(0xFFE9E9E9)),
                ),
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/svg/trip_completed.svg',
                      width: 64,
                      height: 64,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Your Trip Ended',
                      style: TextStyle(
                        fontFamily: 'SF UI Display',
                        fontSize: 18, // font-size: 18px
                        fontWeight: FontWeight.w600, // Semibold = w600
                        height: 1.0, // line-height: 100%
                        letterSpacing: 0, // 0%
                        color: Colors.black, // black color
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Thanks for riding with Quicoo',
                      style: const TextStyle(
                        fontFamily: 'SF UI Display',
                        fontSize: 12, // font-size: 12px
                        fontWeight: FontWeight.w500, // Medium = w500
                        height: 1.0, // line-height: 100%
                        letterSpacing: 0, // 0%
                        color: Color(0xff6A6A6A), // light black
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
