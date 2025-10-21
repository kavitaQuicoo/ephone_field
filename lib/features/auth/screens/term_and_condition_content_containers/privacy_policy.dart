import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/features/auth/widgets/title_subtitle.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle('Privacy Policy – Quicoo Pty Ltd'),
        sectionBody('Effective Date: 01/04/2025'),
        sectionBody('Company Name: Quicoo Pty Ltd'),
        sectionBody('ABN: 47 673 468 909'),
        sectionBody('Jurisdiction: Victoria, Australia'),
        sectionBody('Contact: support@quicoo.com'),

        sectionSubtitle('1. Introduction'),
        sectionBody(
          'At Quicoo Pty Ltd ("Quicoo", "we", "us", or "our"), we are committed to protecting your privacy and personal information '
          'in accordance with the Privacy Act 1988 (Cth) and the Australian Privacy Principles (APPs). '
          'This Privacy Policy outlines how we collect, use, store, and disclose your personal information when you interact with our pre-launch website.',
        ),

        sectionSubtitle('2. What Information We Collect'),
        bulletPoint('Full Name'),
        bulletPoint('Email Address'),
        bulletPoint('Mobile Number (optional)'),
        bulletPoint('Any other voluntarily provided details'),
        sectionBody(
          'We do not collect sensitive information (e.g. health, biometric, or financial data) at this stage.',
        ),

        sectionSubtitle('3. How We Collect Information'),
        bulletPoint(
          'When you complete the expression of interest or waitlist form',
        ),
        bulletPoint('When you contact us via email or web form'),
        bulletPoint(
          'When you subscribe to updates or marketing communications',
        ),
        sectionBody(
          'We collect information directly from you. No data is collected from third parties.',
        ),

        sectionSubtitle('4. Why We Collect Your Information'),
        bulletPoint('To contact you about your expression of interest'),
        bulletPoint(
          'To send updates about Quicoo services and onboarding opportunities',
        ),
        bulletPoint('To understand regional demand and improve services'),
        bulletPoint('To provide marketing (only if you’ve opted in)'),

        sectionSubtitle('5. Disclosure of Information'),
        sectionBody(
          'We do not sell or rent your data. We may disclose your data:',
        ),
        bulletPoint('With your consent'),
        bulletPoint(
          'To third-party service providers under strict confidentiality',
        ),
        bulletPoint('When legally required (e.g., court order)'),

        sectionSubtitle('6. International Data Transfers'),
        sectionBody(
          'Your personal data is stored securely on servers in Australia. '
          'If third-party platforms (e.g., email providers) transfer data overseas, we ensure they:',
        ),
        bulletPoint('Are reputable and meet data protection standards'),
        bulletPoint('Comply with Australian privacy regulations'),

        sectionSubtitle('7. Data Security'),
        sectionBody(
          'We use reasonable measures to protect your personal data from:',
        ),
        bulletPoint('Misuse, interference, or loss'),
        bulletPoint('Unauthorized access, modification, or disclosure'),
        sectionBody(
          'Security practices include encryption, access controls, and secure server environments.',
        ),
        sectionBody('However, no internet transmission is 100% secure.'),

        sectionSubtitle('8. Accessing and Correcting Your Information'),
        sectionBody('You can request to:'),
        bulletPoint('Access personal information we hold about you'),
        bulletPoint('Update or correct your personal details'),
        sectionBody(
          'Email support@quicoo.com to make a request. Identity verification may be required.',
        ),

        sectionSubtitle('9. Opting Out of Communications'),
        sectionBody('You may opt out of marketing communications by:'),
        bulletPoint('Clicking the "unsubscribe" link in emails'),
        bulletPoint('Contacting us directly'),
        sectionBody('We may still contact you for important service updates.'),

        sectionSubtitle('10. Retention of Information'),
        sectionBody(
          'We keep your data only as long as needed for the purposes it was collected, or as required by law. '
          'You can request deletion by contacting us.',
        ),

        sectionSubtitle('11. Use of Cookies & Web Tracking'),
        sectionBody('Our site may use cookies or tracking tools to:'),
        bulletPoint('Understand user activity'),
        bulletPoint('Improve user experience'),
        bulletPoint('Analyze traffic for insights'),
        sectionBody(
          'Cookies do not store personal data unless you voluntarily provide it. You may disable cookies in your browser.',
        ),

        sectionSubtitle('12. Changes to This Policy'),
        sectionBody(
          'We may update this policy to reflect changes in law, technology, or practices. '
          'Any updates will be posted on this page with a new "Effective Date".',
        ),

        sectionSubtitle('13. Complaints or Concerns'),
        sectionBody(
          'If you believe we have mishandled your information or violated the APPs, contact us first. '
          'If unsatisfied with our response, escalate to the OAIC at www.oaic.gov.au.',
        ),

        sectionSubtitle('14. Contact Us'),
        sectionBody('For all privacy-related queries, contact:'),
        bulletPoint('Quicoo Pty Ltd'),
        bulletPoint('Email: support@quicoo.com'),
        bulletPoint('ABN: 47 673 468 909'),
      ],
    );
  }
}
