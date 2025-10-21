class CountryDataModel {
  final int totalRecords;
  final List<CountryModel> countries;

  const CountryDataModel({required this.totalRecords, required this.countries});

  factory CountryDataModel.fromJson(Map<String, dynamic> json) {
    return CountryDataModel(
      totalRecords: json['totalRecords'],
      countries: (json['countries'] as List)
          .map((e) => CountryModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'totalRecords': totalRecords,
    'countries': countries.map((e) => (e).toJson()).toList(),
  };
}

class CountryModel {
  final String countryCode;
  final String countryName;
  final String countryFlag;

  const CountryModel({
    required this.countryCode,
    required this.countryName,
    required this.countryFlag,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) {
    return CountryModel(
      countryCode: json['countryCode'],
      countryName: json['countryName'],
      countryFlag: json['countryFlag'],
    );
  }

  Map<String, dynamic> toJson() => {
    'countryCode': countryCode,
    'countryName': countryName,
    'countryFlag': countryFlag,
  };
}
