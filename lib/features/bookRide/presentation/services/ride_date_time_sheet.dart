import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/terms_conditions_screen.dart';

class RideDateTimeSheet {
  static Future<bool> show(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const _RideDateTimePickerSheet(),
    );
    return result ?? false;
  }
}

class _RideDateTimePickerSheet extends StatefulWidget {
  const _RideDateTimePickerSheet();

  @override
  State<_RideDateTimePickerSheet> createState() =>
      _RideDateTimePickerSheetState();
}

class _RideDateTimePickerSheetState extends State<_RideDateTimePickerSheet> {
  DateTime selectedDate = DateTime.now().add(const Duration(minutes: 30));
  TimeOfDay selectedTime = TimeOfDay.fromDateTime(
    DateTime.now().add(const Duration(minutes: 30)),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: const Text(
              "Ride Later",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.black,
                fontFamily: "SF UI Display",
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: const Text(
              "Choose your preferred date & time",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Color(0xFF6B7280),
                fontFamily: "SF UI Display",
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Date Picker
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const Icon(Icons.calendar_today, color: Colors.green),
              title: Center(
                child: Text(
                  "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              ),
              trailing: const Icon(Icons.arrow_drop_down, color: Colors.grey),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 7)),
                );
                if (date != null) {
                  setState(() => selectedDate = date);
                }
              },
            ),
          ),

          const SizedBox(height: 12),

          // Time Picker
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: const Icon(Icons.access_time, color: Colors.green),
              title: Center(
                child: Text(
                  selectedTime.format(context),
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              ),
              trailing: const Icon(Icons.arrow_drop_down, color: Colors.grey),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: selectedTime,
                );
                if (time != null) {
                  setState(() => selectedTime = time);
                }
              },
            ),
          ),

          const SizedBox(height: 16),
          // Why Choose Ride Later?
          const Text(
            "Why Choose Ride Later?",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
              fontFamily: "SF UI Display",
            ),
          ),

          const SizedBox(height: 16),

          // Features list with better spacing and icons
          _buildFeature(
            icon: "assets/images/watch.png",
            title: "Flexible Pickup",
            description: "Book up to 45 mins in advance for convenience.",
          ),
          const SizedBox(height: 16),
          _buildFeature(
            icon: "assets/images/watch2.png",
            title: "No-Rush Wait Time",
            description: "Enjoy up to 10 mins of free driver wait time.",
          ),
          const SizedBox(height: 16),
          _buildFeature(
            icon: "assets/images/thumb.png",
            title: "Hassle-Free Cancellation",
            description: "Cancel free up to 45 mins before pickup.",
          ),

          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TermsConditionsScreen(),
                    ),
                  );
                },
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Terms & Conditions",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                          fontFamily: "SF UI Display",
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.open_in_new, size: 14, color: Colors.blue),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Continue Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Continue",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.limeAccent,
                  fontFamily: "SF UI Display",
                ),
              ),
            ),
          ),

          // Terms and Conditions Link
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildFeature({
    required String icon,
    required String title,
    required String description,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Image.asset(icon),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              Text(
                description,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
