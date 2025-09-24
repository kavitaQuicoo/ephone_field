class ServicesModel {
  final int totalRecords;
  final List<ServiceModel> services;

  ServicesModel({required this.totalRecords, required this.services});

  factory ServicesModel.fromJson(Map<String, dynamic> json) {
    return ServicesModel(
      totalRecords: json['totalRecords'],
      services: (json['services'] as List<dynamic>)
          .map((e) => ServiceModel.fromJson(e))
          .toList(),
    );
  }
}

class ServiceModel {
  final String serviceGuid;
  final String serviceName;
  final String serviceDesc;
  final String serviceIcon;
  final List<ServiceModel> services;

  ServiceModel({
    required this.serviceGuid,
    required this.serviceName,
    required this.serviceDesc,
    required this.serviceIcon,
    required this.services,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      serviceGuid: json['serviceGuid'],
      serviceName: json['serviceName'],
      serviceDesc: json['serviceDesc'],
      serviceIcon: json['serviceIcon'],
      services: (json['services'] as List<dynamic>)
          .map((e) => ServiceModel.fromJson(e))
          .toList(),
    );
  }
}
