import 'package:expansion_widget/expansion_widget.dart';
import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/features/auth/models/services_model.dart';
import 'package:quicoo_driver_app/features/auth/widgets/contribution_expandable_item.dart';
import 'package:quicoo_driver_app/gen/assets.gen.dart';
import 'package:sizer/sizer.dart';

class ContributionExpandableCard extends StatefulWidget {
  final ServiceModel service;
  final Function(ServiceModel selectedVehicle) onSelect;
  final List<ServiceModel> selectedServices;
  final bool isDisabled;
  // ignore: prefer_const_constructors_in_immutables
  ContributionExpandableCard({
    super.key,
    required this.service,
    required this.onSelect,
    required this.selectedServices,
    this.isDisabled = false,
  });

  @override
  State<ContributionExpandableCard> createState() =>
      _ContributionExpandableCardState();
}

class _ContributionExpandableCardState
    extends State<ContributionExpandableCard> {
  Widget _buildCard(String name, String subt, bool isSelected) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: ContributionExpandableItem(
        isSelected: isSelected,
        // tag: "Delivery",
        title: name,
        subtitle: subt,
        // info: Text.rich(
        //   TextSpan(
        //     text: 'Max Limit: ',
        //     style: TextStyle(
        //       fontSize: 10.px,
        //       fontWeight: FontWeight.w500,
        //       color: AppColors.grey_500,
        //     ),
        //     children: <InlineSpan>[
        //       TextSpan(
        //         text: '20Kgs',
        //         style: TextStyle(
        //           fontSize: 10.px,
        //           fontWeight: FontWeight.w500,
        //           color: AppColors.grey_200,
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
        image: Assets.images.sedanLeftAngle.image(width: 88.px),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionWidget(
      titleBuilder: (animationValue, easeInValue, isExpanded, toggleFunction) =>
          InkWell(
            borderRadius: BorderRadius.circular(10.px),
            onTap: widget.isDisabled
                ? null
                : () => toggleFunction(animated: true),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  width: 100.w,
                  decoration: BoxDecoration(
                    color: widget.isDisabled
                        ? Color.fromRGBO(27, 136, 162, 0.15)
                        : AppColors.grey_50.withAlpha(50),
                    borderRadius: BorderRadius.circular(10.px),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.service.serviceName,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16.px,
                              color: widget.isDisabled
                                  ? AppColors.grey_200
                                  : AppColors.grey_500,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            widget.service.serviceDesc,
                            style: TextStyle(
                              color: AppColors.grey_200,
                              fontSize: 12.px,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          // Row(
                          //   children: [
                          //     Text(
                          //       "Age:",
                          //       style: TextStyle(
                          //         color: AppColors.grey_500,
                          //         fontSize: 12.px,
                          //         fontWeight: FontWeight.w500,
                          //       ),
                          //     ),
                          //     SizedBox(width: 2.w),
                          //     Text(
                          //       "20+",
                          //       style: TextStyle(
                          //         color: AppColors.grey_200,
                          //         fontSize: 12.px,
                          //         fontWeight: FontWeight.w500,
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          // Row(
                          //   children: [
                          //     Text(
                          //       "Vehicle:",
                          //       style: TextStyle(
                          //         color: AppColors.grey_500,
                          //         fontSize: 12.px,
                          //         fontWeight: FontWeight.w500,
                          //       ),
                          //     ),
                          //     SizedBox(width: 2.w),
                          //     Text(
                          //       "Registered; 2009 or newer",
                          //       style: TextStyle(
                          //         color: AppColors.grey_200,
                          //         fontSize: 12.px,
                          //         fontWeight: FontWeight.w500,
                          //       ),
                          //     ),
                          //   ],
                          // ),
                          // Text.rich(
                          //   TextSpan(
                          //     text: 'License:',
                          //     style: TextStyle(
                          //       color: AppColors.grey_500,
                          //       fontSize: 12.px,
                          //       fontWeight: FontWeight.w500,
                          //     ),
                          //     children: <InlineSpan>[
                          //       TextSpan(
                          //         text:
                          //             ' Unrestricted in state driving license;\nhave held full Aus. license for 12+months',
                          //         style: TextStyle(
                          //           fontSize: 12.px,
                          //           fontWeight: FontWeight.w500,
                          //           color: AppColors.grey_200,
                          //         ),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                        ],
                      ),
                      Assets.images.sedanLeftAngle.image(width: 20.w),
                    ],
                  ),
                ),

                if (widget.isDisabled)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(158, 158, 158, 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Coming Soon!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 24,
                          height: 29 / 24, // line-height / font-size = 1.208
                          letterSpacing:
                              -0.011 * 24, // Convert em to logical pixels
                          color: Color(0xFF212121),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      content: Column(
        children: [
          ...widget.service.services.map((e) {
            var isTrue = widget.selectedServices.any((element) {
              return element.serviceGuid == e.serviceGuid;
            });
            return GestureDetector(
              onTap: () {
                widget.onSelect(e);
                //setState(() {});
              },
              child: _buildCard(e.serviceName, e.serviceDesc, isTrue),
            );
          }),
          SizedBox(height: 2.h),

          // ContributionExpandableItem(
          //   tag: "Rideshare",
          //   title: "Q-Rental",
          //   subtitle: "Customers hire a car + driver",
          //   info: Text.rich(
          //     TextSpan(
          //       text: 'Standard: ',
          //       style: TextStyle(
          //         fontSize: 10.px,
          //         fontWeight: FontWeight.w500,
          //         color: AppColors.grey_500,
          //       ),
          //       children: <InlineSpan>[
          //         TextSpan(
          //           text: 'All type',
          //           style: TextStyle(
          //             fontSize: 10.px,
          //             fontWeight: FontWeight.w500,
          //             color: AppColors.grey_200,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          //   image: Assets.images.sedanLeftAngle.image(width: 88.px),
          // ),
          // SizedBox(height: 1.h),

          // ContributionExpandableItem(
          //   tag: "Delivery",
          //   title: "Click & Collect",
          //   subtitle: "Fast and reliable parcel delivery",
          //   info: Text.rich(
          //     TextSpan(
          //       text: 'Max Limit: ',
          //       style: TextStyle(
          //         fontSize: 10.px,
          //         fontWeight: FontWeight.w500,
          //         color: AppColors.grey_500,
          //       ),
          //       children: <InlineSpan>[
          //         TextSpan(
          //           text: '20Kgs',
          //           style: TextStyle(
          //             fontSize: 10.px,
          //             fontWeight: FontWeight.w500,
          //             color: AppColors.grey_200,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          //   image: Assets.images.sedanLeftAngle.image(width: 88.px),
          // ),
          // SizedBox(height: 1.h),
          // ContributionExpandableItem(
          //   tag: "Rideshare",
          //   title: "Q-Rental",
          //   subtitle: "Customers hire a car + driver",
          //   info: Text.rich(
          //     TextSpan(
          //       text: 'Standard: ',
          //       style: TextStyle(
          //         fontSize: 10.px,
          //         fontWeight: FontWeight.w500,
          //         color: AppColors.grey_500,
          //       ),
          //       children: <InlineSpan>[
          //         TextSpan(
          //           text: 'All type',
          //           style: TextStyle(
          //             fontSize: 10.px,
          //             fontWeight: FontWeight.w500,
          //             color: AppColors.grey_200,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          //   image: Assets.images.sedanLeftAngle.image(width: 88.px),
          // ),
          // SizedBox(height: 1.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Text(
              "Reminder: Drivers can enable or disable Q-Flexi, Q-Delivery, Click & Collect services anytime via Manage Services.",
              style: TextStyle(
                color: AppColors.purple_300,
                fontSize: 15.px,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      //ContributionExpandableCardType.courier => Column(
      //  children: [
      // SizedBox(height: 2.h),
      // ContributionExpandableItem(
      //   tag: "Delivery",
      //   title: "Q-Courier",
      //   subtitle: "Everyday rides made simple.",
      //   image: Assets.images.sedanLeftAngle.image(width: 88.px),
      // ),
      // SizedBox(height: 1.h),

      // ContributionExpandableItem(
      //   tag: "Delivery",
      //   title: "Bid to Book",
      //   subtitle: "Professional rides, every time.",

      //   image: Assets.images.sedanLeftAngle.image(width: 88.px),
      // ),
      // SizedBox(height: 1.h),
      // ContributionExpandableItem(
      //   tag: "Delivery",
      //   title: "Hire a Vehicle",
      //   subtitle: "Professional rides, every time.",
      //   image: Assets.images.sedanLeftAngle.image(width: 88.px),
      // ),
      // SizedBox(height: 1.h),
      // ContributionExpandableItem(
      //   tag: "Delivery",
      //   title: "Click & Collect",
      //   subtitle: "Fast and reliable parcel delivery",
      //   info: Text.rich(
      //     TextSpan(
      //       text: 'Max Limit: ',
      //       style: TextStyle(
      //         fontSize: 10.px,
      //         fontWeight: FontWeight.w500,
      //         color: AppColors.grey_500,
      //       ),
      //       children: <InlineSpan>[
      //         TextSpan(
      //           text: '20Kgs',
      //           style: TextStyle(
      //             fontSize: 10.px,
      //             fontWeight: FontWeight.w500,
      //             color: AppColors.grey_200,
      //           ),
      //         ),
      //       ],
      //     ),
      //   ),
      //   image: Assets.images.sedanLeftAngle.image(width: 88.px),
      // ),
      //  ],
      // ),
      //},
    );
  }
}

enum ContributionExpandableCardType { rider, courier }
