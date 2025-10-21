import 'package:flutter/material.dart';

class GenderSelectionContainer extends StatefulWidget {
  final String? selectedGender;
  final ValueChanged<String?> onGenderSelected;

  const GenderSelectionContainer({
    super.key,
    required this.onGenderSelected,
    this.selectedGender,
  });

  @override
  _GenderSelectionContainerState createState() =>
      _GenderSelectionContainerState();
}

class _GenderSelectionContainerState extends State<GenderSelectionContainer> {
  @override
  void initState() {
    selectedGender = widget.selectedGender;
    super.initState();
  }

  String? selectedGender;
  final List<String> genders = ['Male', 'Female', 'Other'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Text(
            'Gender:',
            style: TextStyle(
              fontFamily: 'SF UI Display',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: Color(0xFF212121),
            ),
          ),
          SizedBox(height: 12),

          // Gender options in a single row
          Row(
            children: genders.map((gender) {
              bool isSelected = selectedGender == gender;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedGender = gender;
                    widget.onGenderSelected(selectedGender); // 🔁 callback
                  });
                },
                child: Row(
                  children: [
                    // Circle indicator
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey, width: 2),
                        color: isSelected
                            ? Color(0xFFBFFA39)
                            : Colors.transparent,
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          : null,
                    ),
                    SizedBox(width: 8),

                    // Gender label
                    Text(
                      gender,
                      style: TextStyle(
                        fontFamily: 'SF UI Display',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF212121),
                      ),
                    ),
                    SizedBox(width: 24), // spacing between options
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
