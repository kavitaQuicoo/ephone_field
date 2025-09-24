import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/api/execute_future.dart';
import 'package:quicoo_driver_app/core/ui/colors.dart';
import 'package:quicoo_driver_app/core/ui/widgets/back_button.dart';
import 'package:quicoo_driver_app/core/ui/widgets/custom_button.dart';
import 'package:quicoo_driver_app/features/auth/models/tern_and_condition_documents.dart';
import 'package:quicoo_driver_app/injection_container.dart';
import 'package:quicoo_driver_app/state/onboarding_state/onboarding_state.dart';
import 'package:quicoo_driver_app/state/user_app_state/user_app_state.dart';
import 'package:core/core.dart';
import 'package:sizer/sizer.dart';

class TermAndConditionViewScreen extends StatefulWidget {
  final DriverDocument doc;
  const TermAndConditionViewScreen({super.key, required this.doc});

  @override
  State<TermAndConditionViewScreen> createState() =>
      _TermAndConditionViewScreenState();
}

class _TermAndConditionViewScreenState
    extends State<TermAndConditionViewScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _scrolledCompleted = false;

  void accpted() {
    _scrolledCompleted = !_scrolledCompleted;
    setState(() {});
  }

 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(14.h),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomBackButton(),
                SizedBox(height: 2.w),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    widget.doc.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.grey_500,
                      fontSize: 24.px,
                      fontWeight: FontWeight.w700,
                      overflow: TextOverflow.clip,
                    ),
                  ),
                ),
                //Spacer(),
              ],
            ),
          ],
        ),
      ),
      body: StateListenableBuilder<OnboardingState>(
        builder: (context, state, child) {
          return Column(
            children: [
              Expanded(child: _DemoContent(accpted)),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CustomButton(
                  title: "Continue",
                  enabled: _scrolledCompleted,
                  onTap: () async {
                    var result = await executeFuture(
                      future: () => state.updateDocumentAcceptance(
                       context.read<UserAppState>().currentUser!.userGuid,
                        widget.doc,
                      ),
                      context: context,
                    );
                    if (context.mounted && result != null && result.isSuccess) {
                      context.pop();
                    }
                  },
                ),
              ),
              SizedBox(height: 3.h),
            ],
          );
        },
      ),
    );
  }
}

class _DemoContent extends StatefulWidget {
  final VoidCallback accept;
  const _DemoContent(this.accept, {super.key});

  @override
  State<_DemoContent> createState() => _DemoContentState();
}

class _DemoContentState extends State<_DemoContent> {
  bool _isAccepted = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      //controller: scrollController,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Introduction'),
          _sectionBody(
            'Quicoo is dedicated to driver and passenger safety through strict adherence to fatigue management regulations. '
            'This policy outlines guidelines for managing driving hours, mandatory breaks, and rest periods to ensure compliance, '
            'reduce fatigue-related risks, and promote responsible driving.',
          ),

          _sectionTitle('Policy Objective'),
          _sectionBody(
            'To prevent fatigue-related incidents and ensure safe operations, Quicoo mandates compliance with the Australian National Fatigue Management Guidelines '
            'and state-specific regulations in South Australia (SA) and Victoria (VIC). By accepting this policy, drivers agree to adhere to these guidelines, safety instructions, and all applicable laws.',
          ),

          _sectionTitle('Driving Hours and Rest Requirements'),
          _sectionSubtitle('Daily Driving Hours:'),
          _bulletPoint(
            'Maximum of 12 hours of driving within any 24-hour period.',
          ),
          _bulletPoint(
            'A mandatory 8-hour continuous rest period is required after completing the 12-hour limit.',
          ),

          _sectionSubtitle('Break Requirements:'),
          _bulletPoint(
            'Short Breaks: Take a 15-minute break after driving continuously for 5.5 hours.',
          ),
          _bulletPoint(
            'Extended Breaks: After 8 hours of driving, take a 30-minute rest, divided into two 15-minute intervals if necessary.',
          ),

          _sectionSubtitle('Weekly Driving Limits:'),
          _bulletPoint(
            'Drivers must not exceed 60 hours of driving within 7 days.',
          ),
          _bulletPoint(
            'A 24-hour consecutive rest period is mandatory after any seven-day driving period.',
          ),

          _sectionSubtitle('Automatic Enforcement:'),
          _bulletPoint(
            'If your driving time reaches the limit while on a trip, you will be automatically logged off immediately after completing the trip.',
          ),

          _sectionTitle('Fatigue Prevention and Safety Measures'),
          _sectionSubtitle('Before Driving:'),
          _bulletPoint('Get sufficient sleep (7–9 hours recommended).'),
          _bulletPoint('Avoid alcohol and medications that cause drowsiness.'),
          _bulletPoint(
            'Do not drive after being awake for more than 15 consecutive hours.',
          ),

          _sectionSubtitle('While Driving:'),
          _bulletPoint(
            'Watch for signs of fatigue such as yawning, wandering thoughts, or missed road signs.',
          ),
          _bulletPoint('Take regular breaks in safe, designated areas.'),
          _bulletPoint('Stay hydrated and avoid heavy meals during shifts.'),

          _sectionSubtitle('Real-Time Monitoring:'),
          _bulletPoint(
            'The Quicoo app tracks your driving and rest hours in real-time and sends alerts when breaks or rest periods are due.',
          ),

          _sectionTitle('State-Specific Regulations (SA & VIC)'),
          _sectionSubtitle('Driving Limits:'),
          _bulletPoint('Maximum of 12 hours of driving per day.'),
          _bulletPoint(
            'Minimum 10-hour continuous rest period within a 24-hour cycle.',
          ),

          _sectionSubtitle('Break Requirements:'),
          _bulletPoint(
            'Take a 15-minute break after driving for 5.15 hours continuously.',
          ),
          _bulletPoint(
            'Total work hours cannot exceed 72 hours in any 7-day period.',
          ),

          _sectionSubtitle('Non-Compliance Penalties:'),
          _bulletPoint(
            'Drivers failing to meet these requirements may face fines, license disqualification, or penalties enforced by state authorities.',
          ),

          _sectionTitle('Consequences for Non-Compliance'),
          _bulletPoint(
            'Temporary suspension or permanent deactivation from the Quicoo platform.',
          ),
          _bulletPoint('Penalties or fines as per state-specific regulations.'),
          _bulletPoint(
            'Increased risk of accidents, leading to potential legal consequences.',
          ),

          _sectionTitle('Driver Responsibilities'),
          _bulletPoint(
            'Self-Assessment: Drivers must assess their fitness before and during shifts. If fatigued, stop driving and rest immediately.',
          ),
          _bulletPoint(
            'Compliance with Notifications: Follow all alerts and notifications issued by the Quicoo app regarding break times and driving limits.',
          ),

          _sectionTitle('Stay Informed'),
          _sectionBody(
            'Quicoo periodically updates this policy to align with new regulations. '
            'Please review the latest version regularly on the Quicoo app or website to stay informed and ensure compliance.',
          ),

          const SizedBox(height: 16),
          Center(
            child: Text(
              'Drive Safely. Rest Regularly. Stay Compliant.',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.green[700],
              ),
            ),
          ),
          Row(
            children: [
              Checkbox(
                value: _isAccepted,
                onChanged: (bool? value) {
                  widget.accept.call();
                  setState(() {
                    _isAccepted = value ?? false;
                  });
                },
              ),
              GestureDetector(
                onTap: () {
                  widget.accept.call();
                  setState(() {
                    _isAccepted = !_isAccepted;
                  });
                },
                child: Text('I accept', style: TextStyle(fontSize: 16.0)),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 6),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _sectionSubtitle(String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        subtitle,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _sectionBody(String content) {
    return Text(content, style: const TextStyle(fontSize: 14, height: 1.5));
  }

  Widget _bulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("•  ", style: TextStyle(fontSize: 14)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
