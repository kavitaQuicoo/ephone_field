import 'dart:convert';

StepInfoModel stepInfoModelFromJson(String str) =>
    StepInfoModel.fromJson(json.decode(str));

String stepInfoModelToJson(StepInfoModel data) => json.encode(data.toJson());

class StepInfoModel {
  String? status;
  List<Route>? routes;

  StepInfoModel({this.status, this.routes});

  factory StepInfoModel.fromJson(Map<String, dynamic> json) => StepInfoModel(
        status: json["status"],
        routes: json["routes"] == null
            ? []
            : List<Route>.from(json["routes"]!.map((x) => Route.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "routes": routes == null
            ? []
            : List<dynamic>.from(routes!.map((x) => x.toJson())),
      };
}

class Route {
      String? geometry;

  double? distance; // in meters
  double? duration; // in seconds
  List<Leg>? legs;

  Route({this.distance, this.duration, this.legs, this.geometry});

  factory Route.fromJson(Map<String, dynamic> json) => Route(
        distance: json["distance"]?.toDouble(),
        duration: json["duration"]?.toDouble(),
        geometry: json["geometry"],
        legs: json["legs"] == null
            ? []
            : List<Leg>.from(json["legs"]!.map((x) => Leg.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "geometry": geometry,
        "distance": distance,
        "duration": duration,
        "legs": legs == null
            ? []
            : List<dynamic>.from(legs!.map((x) => x.toJson())),
      };
}

class Leg {
  Distance? distance;
  Distance? duration;
  List<Step>? steps;

  Leg({this.distance, this.duration, this.steps});

  factory Leg.fromJson(Map<String, dynamic> json) => Leg(
        distance: json["distance"] == null
            ? null
            : Distance.fromJson(json["distance"]),
        duration: json["duration"] == null
            ? null
            : Distance.fromJson(json["duration"]),
        steps: json["steps"] == null
            ? []
            : List<Step>.from(json["steps"]!.map((x) => Step.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "distance": distance?.toJson(),
        "duration": duration?.toJson(),
        "steps": steps == null
            ? []
            : List<dynamic>.from(steps!.map((x) => x.toJson())),
      };
}

class Distance {
  int? value;

  Distance({this.value});

  factory Distance.fromJson(Map<String, dynamic> json) =>
      Distance(value: json["value"]);

  Map<String, dynamic> toJson() => {"value": value};
}

class Step {
  String? geometry;
  Distance? distance;
  Distance? duration;
  String? name;
  Maneuver? maneuver;

  Step({this.geometry, this.distance, this.duration, this.name, this.maneuver});

  factory Step.fromJson(Map<String, dynamic> json) => Step(
        geometry: json["geometry"],
        distance: json["distance"] == null
            ? null
            : Distance.fromJson(json["distance"]),
        duration: json["duration"] == null
            ? null
            : Distance.fromJson(json["duration"]),
        name: json["name"],
        maneuver: json["maneuver"] == null
            ? null
            : Maneuver.fromJson(json["maneuver"]),
      );

  Map<String, dynamic> toJson() => {
        "geometry": geometry,
        "distance": distance?.toJson(),
        "duration": duration?.toJson(),
        "name": name,
        "maneuver": maneuver?.toJson(),
      };
}

class Maneuver {
  int? bearing;
  String? instruction;

  Maneuver({this.bearing, this.instruction});

  factory Maneuver.fromJson(Map<String, dynamic> json) => Maneuver(
        bearing: json["bearing"],
        instruction: json["instruction"],
      );

  Map<String, dynamic> toJson() => {
        "bearing": bearing,
        "instruction": instruction,
      };
}
