class VisaClassModel {
  final int totalRecords;
  final List<VisaSubclassGroupModel> visaSubclasses;

  VisaClassModel({required this.totalRecords, required this.visaSubclasses});

  factory VisaClassModel.fromJson(Map<String, dynamic> json) {
    //   if (json['items'] != null) {
    //   items = <OutEntryItemModel>[];
    //   json['visaClasses'].forEach((v) {
    //     items.add(OutEntryItemModel.fromJson(v));
    //   });
    // }
    return VisaClassModel(
      totalRecords: json['totalRecords'],
      visaSubclasses: (json['visaClasses'] as List).map((e) {
        return VisaSubclassGroupModel.fromJson(e);
      }).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRecords': totalRecords,
      'visaSubclasses': visaSubclasses.map((e) => e.toJson()).toList(),
    };
  }
}

class VisaSubclassGroupModel {
  final String className;
  final List<VisaSubclass> subClasses;

  VisaSubclassGroupModel({required this.className, required this.subClasses});

  factory VisaSubclassGroupModel.fromJson(Map<String, dynamic> json) {
    return VisaSubclassGroupModel(
      className: json['className'],
      subClasses: (json['SubClasses'] as List)
          .map((e) => VisaSubclass.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ClassName': className,
      'SubClasses': subClasses.map((e) => e.toJson()).toList(),
    };
  }
}

class VisaSubclass {
  final String visaClassGuid;
  final String classCode;
  final String className;

  VisaSubclass({
    required this.visaClassGuid,
    required this.classCode,
    required this.className,
  });

  factory VisaSubclass.fromJson(Map<String, dynamic> json) {
    return VisaSubclass(
      visaClassGuid: json['visaClassGuid'],
      classCode: json['classCode'],
      className: json['className'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'visaClassGuid': visaClassGuid,
      'classCode': classCode,
      'className': className,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is VisaSubclass &&
        other.visaClassGuid == visaClassGuid &&
        other.classCode == classCode &&
        other.className == className;
  }

  @override
  int get hashCode =>
      visaClassGuid.hashCode ^ classCode.hashCode ^ className.hashCode;
}
