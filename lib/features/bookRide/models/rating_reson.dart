class RatingReson {
  final int id;
  final String reason;

  const RatingReson._(this.id, this.reason);

  // Positive Reasons
  static const onTimePickup = RatingReson._(6, "On Time Pick-Up");
  static const politeBehaviour = RatingReson._(7, "Polite Behaviour");
  static const cleanliness = RatingReson._(8, "Clealiness");
  static const safeDriving = RatingReson._(10, "Safe Driving");
  static const knowsRoute = RatingReson._(11, "Knows the route");
  static const goodMusic = RatingReson._(12, "Good Music");
  static const respectful = RatingReson._(12, "Respectful");
  static const cleanCar = RatingReson._(108, "Clean Car");

  // Negative Reasons
  static const rudeBehaviour = RatingReson._(101, "Rude Behaviour");
  static const latePickup = RatingReson._(102, "Late Pick-Up");
  static const dirtyCar = RatingReson._(103, "Untidy Car");
  static const rashDriving = RatingReson._(104, "Rash Driving");
  static const harshBraking = RatingReson._(105, "Harsh Braking");
  static const navigationIssue = RatingReson._(106, "Navigation");
  static const disrespectful = RatingReson._(107, "Disrespectful");
  static const badCleanliness = RatingReson._(108, "Cleanliness");
  static const others = RatingReson._(109, "Others");

  static const List<RatingReson> positives = [
    // Positives
    onTimePickup,
    politeBehaviour,
    cleanliness,
    safeDriving,
    knowsRoute,
    goodMusic,
    respectful,
    cleanCar,
  ];

  static const List<RatingReson> negative = [
    rudeBehaviour,
    latePickup,
    dirtyCar,
    rashDriving,
    harshBraking,
    navigationIssue,
    disrespectful,
    badCleanliness,
    others,
  ];
}
