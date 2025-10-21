import 'dart:convert';

class AssetProfileParam {
  final String customId;
  final String name;
  final String description;
  final Map<String, String> attributes;

  AssetProfileParam({
    required this.customId,
    required this.name,
    required this.description,
    required this.attributes,
  });

  factory AssetProfileParam.fromJson(String jsonString) {
    Map<String, String> json = jsonDecode(jsonString);
    return AssetProfileParam(
      customId: json['customId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      attributes: json['attributes'] as Map<String, String>,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customId': customId,
      'description': description,
      'name': name,
      'attributes': attributes,
    };
  }
}
