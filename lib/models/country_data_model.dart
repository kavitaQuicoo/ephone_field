// To parse this JSON data, do
//
//     final countryDataModel = countryDataModelFromJson(jsonString);

import 'dart:convert';

CountryDataModel countryDataModelFromJson(String str) => CountryDataModel.fromJson(json.decode(str));

String countryDataModelToJson(CountryDataModel data) => json.encode(data.toJson());

class CountryDataModel {
    int? totalRecords;
    List<Country>? countries;

    CountryDataModel({
        this.totalRecords,
        this.countries,
    });

    factory CountryDataModel.fromJson(Map<String, dynamic> json) => CountryDataModel(
        totalRecords: json["totalRecords"],
        countries: json["countries"] == null ? [] : List<Country>.from(json["countries"]!.map((x) => Country.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "totalRecords": totalRecords,
        "countries": countries == null ? [] : List<dynamic>.from(countries!.map((x) => x.toJson())),
    };
}

class Country {
    String? countryCode;
    String? countryName;
    String? countryFlag;

    Country({
        this.countryCode,
        this.countryName,
        this.countryFlag,
    });

    factory Country.fromJson(Map<String, dynamic> json) => Country(
        countryCode: json["countryCode"],
        countryName: json["countryName"],
        countryFlag: json["countryFlag"],
    );

    Map<String, dynamic> toJson() => {
        "countryCode": countryCode,
        "countryName": countryName,
        "countryFlag": countryFlag,
    };
}
