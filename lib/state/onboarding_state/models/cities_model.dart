class CitiesModel {
  final int totalRecords;
  //final String countryCode;
  final List<CityModel> cities;

  CitiesModel({
    required this.totalRecords,
    //required this.countryCode,
    required this.cities,
  });

  factory CitiesModel.fromJson(Map<String, dynamic> json) {
    return CitiesModel(
      totalRecords: json['totalRecords'] ?? 0,
      // countryCode: json['countryCode'], // Uncomment if needed
      cities: (json['cities'] != null && json['cities'] is List)
          ? List<CityModel>.from(
              json['cities'].map((x) => CityModel.fromJson(x)),
            )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRecords': totalRecords,
      //'countryCode': countryCode,
      'cities': cities.map((x) => x.toJson()).toList(),
    };
  }
}

class CityModel {
  final String cityGuid;
  final String cityName;
  final String latitude;
  final String longitude;

  CityModel({
    required this.cityGuid,
    required this.cityName,
    required this.latitude,
    required this.longitude,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      cityGuid: json['cityGuid'],
      cityName: json['cityName'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cityGuid': cityGuid,
      'cityName': cityName,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CityModel &&
          runtimeType == other.runtimeType &&
          cityGuid == other.cityGuid;

  @override
  int get hashCode => cityGuid.hashCode;

  @override
  String toString() => cityName; // Optional, helps with debugging
}
