enum DocumentStatus { inReview, getStarted, done }

class DocumentItem {
  final String title;
  final String subtitle;
  final DocumentStatus status;

  const DocumentItem({
    required this.title,
    required this.subtitle,
    required this.status,
  });
}

// Example usage
final List<DocumentItem> documentItems = [
  DocumentItem(
    title: 'Profile Photo',
    subtitle: 'Documents Under Review',
    status: DocumentStatus.inReview,
  ),
  DocumentItem(
    title: 'Driver License',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Proof of Identity',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'VEVO Check',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Driver Accreditation',
    subtitle: 'Recommended next step',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'CPVR',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Vehicle Inspection Report',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Vehicle Insurance',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Police Check',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Australian Business Number (ABN)',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Banking Details',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Vehicle Details',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
  DocumentItem(
    title: 'Driver Safety Education',
    subtitle: 'Get Started',
    status: DocumentStatus.getStarted,
  ),
];
