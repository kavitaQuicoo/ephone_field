import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RideReservedScreen extends StatelessWidget {
  const RideReservedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map Background
          Positioned.fill(
            child: Image.asset(
              'assets/bookRide/Basemap.png',
              fit: BoxFit.cover,
            ),
          ),
  Positioned(
            top: 36,
            left: 26,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: null,
                // onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          /// --- Bottom Sheet ---
          DraggableScrollableSheet(
            initialChildSize: 0.75, // half open initially
            minChildSize: 0.2, // can be dragged down to this
            maxChildSize: 0.85, // max height
            builder: (context, scrollController) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 5,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const Text(
                        "Ride Reserved",
                        style: TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w600,
                          fontSize: 23,
                          height: 1.4,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      // Driver details notification
                      const Row(
                        children: [
                          Text(
                            'Driver details will be shared 30mins prior to the scheduled time',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                              fontFamily: "SF UI Display",
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Time and date details
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          border: Border.all(color: Color(0xff9999999)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                // Car type chip
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Color(0xFF9999999),
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Q-Comfort',
                                    style: TextStyle(
                                      fontFamily: 'SF UI Display',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                // Car image
                                Image.asset(
                                  'assets/images/sedan.png',
                                  height: 60,
                                  width: 100,
                                ),
                              ],
                            ),

                            _buildTimeRow('10:25 pm', '12:25am'),
                            const SizedBox(height: 8),
                            _buildDateRow('Thurs, 5 Dec', 'Fri, 6 Dec'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Ride details card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Color(0xff9999999)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Total fare
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text(
                                  'Total Fare',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'SF UI Display',
                                  ),
                                ),
                                Text(
                                  '\$32.44',
                                  style: TextStyle(
                                    fontFamily: 'SF UI Display',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            const Divider(color: Color(0xFF9999999)),
                            const SizedBox(height: 12),

                            // Locations with vertical progress
                            Column(
                              children: [
                                _buildLocationWithProgress(
                                  title: 'Semaphore Beach',
                                  subtitle: 'Esplanade, Semaphore, SA, 5019',
                                  color: Colors.green,
                                  showLine: true,
                                ),

                                // Optional intermediate stop
                                // _buildLocationWithProgress(
                                //   title: 'Adelaide Central Market',
                                //   subtitle: '44-60 Gouger St, Adelaide',
                                //   color: Colors.orange,
                                //   showLine: true,
                                // ),
                                _buildLocationWithProgress(
                                  title: 'Adelaide Oval',
                                  subtitle: 'War Memorial Dr, North Adelaide',
                                  color: Colors.red,
                                  showLine: false,
                                ),
                              ],
                            ),

                            const Divider(color: Color(0xFF9999999)),
                            const SizedBox(height: 12),
                            

                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => context.pop(),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            tileColor: Colors.grey[50],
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

                      // Share Ride Details button
                      InkWell(
                        onTap: () {
                          // Implement share functionality
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Row(
                            children: const [
                              Text(
                                'Share Ride Details',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.blue,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.share, size: 16, color: Colors.blue),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRow(String startTime, String endTime) {
    return Row(
      children: [
        Text(
          startTime,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: "SF UI Display",
          ),
        ),
        const Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(child: Divider()),
                Icon(Icons.arrow_forward, size: 16),
                Expanded(child: Divider()),
              ],
            ),
          ),
        ),
        Text(
          endTime,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: "SF UI Display",
          ),
        ),
      ],
    );
  }

  Widget _buildDateRow(String startDate, String endDate) {
    return Row(
      children: [
        Text(
          startDate,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontFamily: "SF UI Display",
          ),
        ),
        const Spacer(),
        Text(
          endDate,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontFamily: "SF UI Display",
          ),
        ),
      ],
    );
  }
}

Widget _buildLocationWithProgress({
  required String title,
  required String subtitle,
  required Color color,
  required bool showLine,
}) {
  return Stack(
    children: [
      // Vertical connecting line
      if (showLine)
        Positioned(
          left: 5,
          top: 15,
          bottom: 0,
          child: Container(
            width: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color, Colors.grey.shade400],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 2,
                  spreadRadius: 0.5,
                ),
              ],
            ),
          ),
        ),

      // Location row
      Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 5),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 3,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'SF UI Display',
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                      fontFamily: 'SF UI Display',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
