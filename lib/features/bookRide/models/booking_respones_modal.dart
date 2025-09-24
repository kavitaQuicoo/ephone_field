// To parse this JSON data, do
//
//     final bookingResponseModel = bookingResponseModelFromJson(jsonString);

import 'dart:convert';

BookingResponseModel bookingResponseModelFromJson(String str) => BookingResponseModel.fromJson(json.decode(str));

String bookingResponseModelToJson(BookingResponseModel data) => json.encode(data.toJson());

class BookingResponseModel {
    int? responseCode;
    String? message;
    Data? data;

    BookingResponseModel({
        this.responseCode,
        this.message,
        this.data,
    });

    factory BookingResponseModel.fromJson(Map<String, dynamic> json) => BookingResponseModel(
        responseCode: json["responseCode"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "responseCode": responseCode,
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    String? rideGuid;
    int? otp;
    String? paymentIntentId;
    String? paymentIntentStatus;
    String? paymentClientSecret;

    Data({
        this.rideGuid,
        this.otp,
        this.paymentIntentId,
        this.paymentIntentStatus,
        this.paymentClientSecret,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        rideGuid: json["rideGuid"],
        otp: json["otp"],
        paymentIntentId: json["paymentIntentId"],
        paymentIntentStatus: json["paymentIntentStatus"],
        paymentClientSecret: json["paymentClientSecret"],
    );

    Map<String, dynamic> toJson() => {
        "rideGuid": rideGuid,
        "otp": otp,
        "paymentIntentId": paymentIntentId,
        "paymentIntentStatus": paymentIntentStatus,
        "paymentClientSecret": paymentClientSecret,
    };
}
