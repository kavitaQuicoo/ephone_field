import 'package:quicoo_driver_app/core/navigation/routes.dart';

enum DocumentStatus { inReview, getStarted, done }

class DocumentItem {
  final String title;
  final String subtitle;
  final DocumentStatus status;
  final String pathName;

  const DocumentItem({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.pathName,
  });
}

// Example usage
final List<DocumentItem> documentItems = [
  DocumentItem(
    title: 'Profile Photo',
    subtitle: 'Documents Under Review',
    status: DocumentStatus.inReview,
    pathName: AppRoutes.uploadProfilePicture,
  ),
  DocumentItem(
    title: 'Driver License',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadDriverLicense,
  ),
  DocumentItem(
    title: 'Proof of Identity',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadProofOfIdentity,
  ),
  DocumentItem(
    title: 'VEVO Check',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadVevoCheck,
  ),
  DocumentItem(
    title: 'Driver Accreditation',
    subtitle: 'Recommended next step',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadDriverAccreditation,
  ),
  DocumentItem(
    title: 'CPVR',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadCPVR,
  ),
  DocumentItem(
    title: 'Vehicle Inspection Report',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadVehicleInspectionReport,
  ),
  DocumentItem(
    title: 'Vehicle Insurance',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadVehicleInsurance,
  ),
  DocumentItem(
    title: 'Police Check',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadPoliceCheck,
  ),
  DocumentItem(
    title: 'Australian Business Number (ABN)',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadABN,
  ),
  DocumentItem(
    title: 'Banking Details',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadBankingDetails,
  ),
  DocumentItem(
    title: 'Vehicle Details',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadVehicleDetails,
  ),
  DocumentItem(
    title: 'Driver Safety Education',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
    pathName: AppRoutes.uploadDriverSafetyEducation,
  ),
];
