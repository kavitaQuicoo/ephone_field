class VehicleMakeResponse {
  final int totalRecords;
  final List<VehicleMakeModel> makes;

  VehicleMakeResponse({required this.totalRecords, required this.makes});

  factory VehicleMakeResponse.fromJson(Map<String, dynamic> json) {
    return VehicleMakeResponse(
      totalRecords: json['totalRecords'] ?? 0,
      makes:
          (json['makes'] as List<dynamic>?)
              ?.map((e) => VehicleMakeModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRecords': totalRecords,
      'makes': makes.map((e) => e.toJson()).toList(),
    };
  }
}

class VehicleMakeModel {
  final String makeGuid;
  final String countryCode;
  final String makeName;

  VehicleMakeModel({
    required this.makeGuid,
    required this.countryCode,
    required this.makeName,
  });

  factory VehicleMakeModel.fromJson(Map<String, dynamic> json) {
    return VehicleMakeModel(
      makeGuid: json['makeGuid'] ?? '',
      countryCode: json['countryCode'] ?? '',
      makeName: json['makeName'] ?? '',
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is VehicleMakeModel &&
        other.makeGuid == makeGuid &&
        other.countryCode == countryCode &&
        other.makeName == makeName;
  }

  Map<String, dynamic> toJson() {
    return {
      'makeGuid': makeGuid,
      'countryCode': countryCode,
      'makeName': makeName,
    };
  }
}
