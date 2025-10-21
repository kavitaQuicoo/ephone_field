import 'dart:convert';

class AssetDetailInfo {
  String? id;
  String? deviceId;
  String? name;
  String? description;
  num? createdAt;
  num? updatedAt;
  Map<String, dynamic>? attributes;

  AssetDetailInfo({
    this.id,
    this.deviceId,
    this.name,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.attributes,
  });

  factory AssetDetailInfo.fromJson(String jsonString) {
    Map<String, dynamic> json = jsonDecode(jsonString)['data']['asset'];
    return AssetDetailInfo(
      id: json['id'],
      deviceId: json['device_id'],
      description: json['description'],
      name: json['name'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      attributes: json['attributes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'device_id': deviceId,
      'description': description,
      'name': name,
      "created_at": createdAt,
      "updated_at": updatedAt,
      'attributes': attributes,
    };
  }
}
