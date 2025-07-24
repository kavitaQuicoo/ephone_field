// ignore_for_file: overridden_fields

import 'package:quicoo_driver_app/features/auth/domain/entity/country_list_response_entity.dart';

class CountryListResponse extends CountryListResponseEntity {
  @override
  final bool status;
  @override
  final List<CountryAPI>? data;
  @override
  final String? message;
  @override
  final Errors? errors;
  @override
  final String? ecode;

  const CountryListResponse({
    required this.status,
    this.data,
    this.message,
    this.errors,
    this.ecode,
  }) : super(
         status: status,
         data: data,
         message: message,
         errors: errors,
         ecode: ecode,
       );

  factory CountryListResponse.fromJson(Map<String, dynamic> json) {
    return CountryListResponse(
      status: json["status"] is bool
          ? json["status"]
          : json["status"].toString().toLowerCase() == "true",
      data: json["data"] != null
          ? List<CountryAPI>.from(
              json["data"].map((x) => CountryAPI.fromJson(x)),
            )
          : null,
      message: json["message"],
      errors: json["errors"] != null ? Errors.fromJson(json["errors"]) : null,
      ecode: json["ecode"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "data": data?.map((x) => x.toJson()).toList(),
      "message": message,
      "errors": errors?.toJson(),
      "ecode": ecode,
    };
  }
}

class CountryAPI {
  final int id;
  final String name;
  final String phonecode;
  final String emoji;
  final String active;

  CountryAPI({
    required this.id,
    required this.name,
    required this.phonecode,
    required this.emoji,
    required this.active,
  });

  factory CountryAPI.fromJson(Map<String, dynamic> json) {
    return CountryAPI(
      id: json["id"],
      name: json["name"],
      phonecode: json["phonecode"],
      emoji: json["emoji"],
      active: json["active"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "phonecode": phonecode,
      "emoji": emoji,
      "active": active,
    };
  }
}

class Errors {
  final String? active;

  Errors({this.active});

  factory Errors.fromJson(Map<String, dynamic> json) {
    return Errors(active: json["active"]);
  }

  Map<String, dynamic> toJson() {
    return {"active": active};
  }
}
