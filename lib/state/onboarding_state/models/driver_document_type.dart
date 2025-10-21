class DriverDocumentType {
  final int id;
  final String name;

  const DriverDocumentType._(this.id, this.name);

  static const DriverDocumentType driverAgreement = DriverDocumentType._(
    1,
    'Driver Agreement',
  );

  static const DriverDocumentType driverSoftwareLicenceAgreement =
      DriverDocumentType._(2, 'Driver Software Licence Agreement');

  static const DriverDocumentType antiFraudPolicy = DriverDocumentType._(
    3,
    'Anti Fraud Policy',
  );

  static const DriverDocumentType complaintHandlingPolicy =
      DriverDocumentType._(4, 'Complaint Handling Policy');

  static const DriverDocumentType driverFatigueManagementPolicy =
      DriverDocumentType._(5, 'Driver Fatigue Management Policy');

  static const DriverDocumentType generalTermsForDriverOffers =
      DriverDocumentType._(6, 'General Terms for Driver Offers');

  static const DriverDocumentType standardTermsForDeliveryServices =
      DriverDocumentType._(7, 'Standard Terms for Delivery Services');

  static const DriverDocumentType driverFacialVerificationNotice =
      DriverDocumentType._(8, 'Driver Facial Verification Notice');

  static const DriverDocumentType privacyPolicy = DriverDocumentType._(
    9,
    'Privacy Policy',
  );

  static const List<DriverDocumentType> values = [
    driverAgreement,
    driverSoftwareLicenceAgreement,
    antiFraudPolicy,
    complaintHandlingPolicy,
    driverFatigueManagementPolicy,
    generalTermsForDriverOffers,
    standardTermsForDeliveryServices,
    driverFacialVerificationNotice,
    privacyPolicy,
  ];
}
