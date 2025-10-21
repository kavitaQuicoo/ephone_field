import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_rating/flutter_rating.dart';
import 'package:intl/intl.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/widgets/route_steper.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/models/earning_model.dart';
import 'package:quicoo_driver_app/features/my_activity_screen/receipt_view.dart';
import 'package:sizer/sizer.dart';

class TripDetailsScreen extends StatefulWidget {
  final EarningModel model;
  const TripDetailsScreen(this.model, {super.key});

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  Polyline? currentRoutePolylines;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;

    // ✅ status ke hisaab se raw date choose karo
    final rawDate = model.status.trim().toLowerCase() == "cancelled"
        ? model.cancelledAt
        : model.completedAt;

    // ✅ parse aur convert to local
    final dateTime = DateTime.tryParse(rawDate ?? "");
    final localTime = dateTime?.toLocal();

    // ✅ format as "05 Oct 2025, 09:15 AM"
    final formattedDateTime = localTime != null
        ? DateFormat("dd MMM yyyy, hh:mm a").format(localTime)
        : "--";

    final formattedDate = localTime != null
        ? "${localTime.day.toString().padLeft(2, '0')} ${_monthName(localTime.month)}"
        : "--";
    String formatDuration(int totalSeconds) {
      final duration = Duration(seconds: totalSeconds);

      if (duration.inHours > 0) {
        // More than 1 hour → Show hours & minutes
        return "${duration.inHours}h ${duration.inMinutes.remainder(60)}m";
      } else if (duration.inMinutes > 0) {
        // More than 1 min → Show minutes & seconds
        return "${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s";
      } else {
        // Less than 1 min → Show only seconds
        return "${duration.inSeconds}s";
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: CustomBackButton(),
        leadingWidth: 18.w,
        centerTitle: true,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Trip Details',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 23,
            height: 1.4,
            color: Color(0xFF212121),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.h),
        child: ListView(
          shrinkWrap: true,
          children: [
            SizedBox(height: 2.h),

            // --- Time & Date ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  formattedDateTime,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF000000),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.black),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.car_repair, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        model.vehicleType,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: Color(0xFF212121),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            // --- Trip Card ---
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE9E9E9)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  // Header: Booking ID & Vehicle
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color.fromRGBO(0, 122, 255, 0.15),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Booking ID: ${model.bookingId}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF212121),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (model.totalFare > 0) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 25.h,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          model.mapUrl, // API से मिलने वाला static map URL
                          fit: BoxFit
                              .fill, // 👈 पूरा image दिखेगा, कुछ भी crop नहीं होगा
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: Colors.grey[300],
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.map,
                                  color: Colors.black54,
                                ),
                              ),
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          (loadingProgress.expectedTotalBytes ??
                                              1)
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 3.h),

                  // --- Address Section ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: RouteStepper(
                      showDistance: false,
                      coordinates: model.coordinates,
                      
                    ),
                  ),
                  _fareRow("Fare", model.totalFare),
                  // _fareRow("Tips", model.baseFare),
                  const Divider(),

                  SizedBox(
                    height: 5.h,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Center(
                              child: Text(
                                "Total Duration: ${formatDuration(model.rideCompletedSeconds)}",
                              ),
                            ),
                          ),
                        ),
                        Container(
                          height: double.infinity,
                          width: 2,
                          color: const Color(0xFFE9E9E9),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Center(
                              child: Text(
                                "Total Distance: ${model.distanceKm} km",
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 3.h),
            if (model.totalFare > 0) ...[
              // --- Receipt & Invoice Buttons ---
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Receipt Button
                  Container(
                    width: 89,
                    height: 26,
                    margin: const EdgeInsets.only(left: 0),
                    child: OutlinedButton(
                      onPressed: () {
                        if (model.receiptUrl != null &&
                            model.receiptUrl.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PdfViewerPage(pdfUrl: model.receiptUrl),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: const [
                                  Icon(
                                    Icons.info,
                                    color: Colors.black,
                                  ), // leading info icon
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      "Your ride receipt is being generated. Please check back shortly.",
                                    ),
                                  ),
                                ],
                              ),
                              // optional: floating style
                              duration: Duration(seconds: 4),
                            ),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFF1F1F1)),
                        backgroundColor: const Color(0xFFF1F1F1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/images/receipt.png",
                            width: 14,
                            height: 14,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            "Receipt",
                            style: TextStyle(
                              fontFamily: "SF UI Display",
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              height: 1.0,
                              color: Color(0xFF6A6A6A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Container(
                    width: 89,
                    height: 26,
                    margin: const EdgeInsets.only(left: 0),
                    child: OutlinedButton(
                      onPressed: () {
                        if (model.invoiceUrl != null &&
                            model.invoiceUrl.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PdfViewerPage(pdfUrl: model.invoiceUrl),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: const [
                                  Icon(
                                    Icons.info,
                                    color: Colors.black,
                                  ), // leading info icon
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      "Your invoice is being prepared. Please check back in 3 months.",
                                    ),
                                  ),
                                ],
                              ),

                              duration: Duration(seconds: 4),
                            ),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFF1F1F1)),
                        backgroundColor: const Color(0xFFF1F1F1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/images/receipt.png",
                            width: 14,
                            height: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            "Invoice",
                            style: TextStyle(
                              fontFamily: "SF UI Display",
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              height: 1.0,
                              color: Color(0xFF6A6A6A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 2.5.h),

              // --- Driver Rating ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Driver Rating",
                    style: TextStyle(
                      fontFamily: "SF UI Display",
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      height: 1.25, // line-height: 125%
                      letterSpacing: 0,
                      color: Color(0xFF4D4D4D),
                    ),
                  ),
                  const SizedBox(height: 8),
                  StarRating(
                    size: 20.0,
                    rating: (model.driverRating / 20).clamp(0.0, 5.0),
                    color: Colors.amber, // filled stars
                    borderColor: Colors.grey, // empty stars
                    allowHalfRating: true, // half stars enabled
                    starCount: 5,
                    onRatingChanged: null, // null if read-only
                  ),
                ],
              ),
            ],
            Divider(color: const Color(0xFFE9E9E9), height: 2.h),

            SizedBox(height: 1.h),
            Text(
              "Help & Safety",
              style: TextStyle(
                fontFamily: 'SF UI Display',
                fontWeight: FontWeight.w500, // Medium
                fontSize: 16,
                height: 1.0, // line-height 100%
                letterSpacing: 0,
                color: Colors.black, // Text color black
              ),
            ),
            SizedBox(height: 1.h),
            ListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              leading: Image.asset(
                "assets/images/pan1.png",
                width: 24,
                height: 24,
              ),
              title: const Text(
                "Find lost item",
                style: TextStyle(
                  fontFamily: 'SF UI Display',
                  fontWeight: FontWeight.w500, // Medium
                  fontSize: 14,
                  height: 1.25,
                  letterSpacing: 0,
                  color: Color(0xFF4D4D4D),
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Color(0xFF4D4D4D),
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text("Coming Soon"),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating, // floating style
                    margin: const EdgeInsets.all(16), // padding from edges
                  ),
                );
              },
            ),
            Divider(color: const Color(0xFFE9E9E9), height: 1.h),
            ListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              leading: Image.asset(
                "assets/images/pan2.png",
                width: 24,
                height: 24,
              ),
              title: const Text(
                "Report Safety Issue",
                style: TextStyle(
                  fontFamily: 'SF UI Display',
                  fontWeight: FontWeight.w500, // Medium
                  fontSize: 14,
                  height: 1.25,
                  letterSpacing: 0,
                  color: Color(0xFF4D4D4D),
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Color(0xFF4D4D4D),
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text("Coming Soon"),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                  ),
                );
              },
            ),

            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }

  // Helper widget for fare breakdown
  Widget _fareRow(
    String title,
    double amount, {
    bool isTotal = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w500, // Medium = w500
              fontSize: 14,
              height: 1.25, // line-height: 125%
              letterSpacing: 0,
              color: Color(0xFF212121), // #212121
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontFamily: "SF UI Display",
              fontWeight: FontWeight.w600, // Semibold = w600
              fontSize: 14,
              height: 1.4, // line-height: 140%
              letterSpacing: 0, // no extra spacing
              color: Color(0xFF6A6A6A), // #6a6a6a
            ),
          ),
        ],
      ),
    );
  }

  // Helper to get month short name
  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
