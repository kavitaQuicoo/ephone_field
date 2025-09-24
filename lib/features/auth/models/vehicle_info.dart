class VehicleInfo {
  final String age;
  final String vehicle;
  final String license;
  final List<Vehicle> vehicles;

  VehicleInfo({
    required this.age,
    required this.license,
    required this.vehicle,
    required this.vehicles,
  });

  factory VehicleInfo.defaultValues() {
    return VehicleInfo(
      age: "20+",
      license: "Registered; 2009 or newer",
      vehicle:
          "Unrestricted in state driving license;\nhave held full Aus. license for 12+months",
      vehicles: [
        Vehicle(
          id: 1,
          name: "Q-Rental",
          subTitle: "Customers hire a car + driver",
        ),
        Vehicle(
          id: 2,
          name: "Click & Collect",
          subTitle: "Fast and reliable parcel delivery",
        ),
      ],
    );
  }
}

class Vehicle {
  final int id;
  final String name;
  final String subTitle;

  Vehicle({required this.id, required this.name, required this.subTitle});
}
