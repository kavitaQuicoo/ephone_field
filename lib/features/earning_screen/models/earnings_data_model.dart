class EarningsDataModel {
  final PeriodModel period;
  final SummaryModel summary;
  final List<PeriodicDataModel> periodicData;
  final BreakdownModel breakdown;
  final JobStatsModel jobStats;

  bool get isPeriodicDataEmpty {
    if (periodicData.isEmpty) return true;

    return periodicData.every(
      (data) =>
          data.ride == 0 &&
          data.delivery == 0 &&
          data.tips == 0.0 &&
          data.tolls == 0.0,
    );
  }

  EarningsDataModel({
    required this.period,
    required this.summary,
    required this.periodicData,
    required this.breakdown,
    required this.jobStats,
  });

  factory EarningsDataModel.fromJson(Map<String, dynamic> json) {
    return EarningsDataModel(
      period: PeriodModel.fromJson(json['period']),
      summary: SummaryModel.fromJson(json['summary']),
      periodicData: (json['periodicData'] as List<dynamic>)
          .map((e) => PeriodicDataModel.fromJson(e))
          .toList(),
      breakdown: BreakdownModel.fromJson(json['breakdown']),
      jobStats: JobStatsModel.fromJson(json['jobStats']),
    );
  }

  Map<String, dynamic> toJson() => {
    'period': period.toJson(),
    'summary': summary.toJson(),
    'periodicData': periodicData.map((e) => e.toJson()).toList(),
    'breakdown': breakdown.toJson(),
    'jobStats': jobStats.toJson(),
  };
}

class PeriodModel {
  final String from;
  final String to;

  PeriodModel({required this.from, required this.to});

  factory PeriodModel.fromJson(Map<String, dynamic> json) {
    return PeriodModel(from: json['from'], to: json['to']);
  }

  Map<String, dynamic> toJson() => {'from': from, 'to': to};
}

class SummaryModel {
  final double totalEarnings;
  final String currency;

  SummaryModel({required this.totalEarnings, required this.currency});

  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    return SummaryModel(
      totalEarnings: (json['totalEarnings'] as num).toDouble(),
      currency: json['currency'],
    );
  }

  Map<String, dynamic> toJson() => {
    'totalEarnings': totalEarnings,
    'currency': currency,
  };
}

class PeriodicDataModel {
  final String date;
  final int ride;
  final int delivery;
  final double tips;
  final double tolls;

  PeriodicDataModel({
    required this.date,
    required this.ride,
    required this.delivery,
    required this.tips,
    required this.tolls,
  });

  factory PeriodicDataModel.fromJson(Map<String, dynamic> json) {
    return PeriodicDataModel(
      date: json['date'],
      ride: json['ride'],
      delivery: json['delivery'],
      tips: (json['tips'] as num).toDouble(),
      tolls: (json['tolls'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date,
    'ride': ride,
    'delivery': delivery,
    'tips': tips,
    'tolls': tolls,
  };
}

class BreakdownModel {
  final double ride;
  final double delivery;
  final double tips;
  final double tolls;

  BreakdownModel({
    required this.ride,
    required this.delivery,
    required this.tips,
    required this.tolls,
  });

  factory BreakdownModel.fromJson(Map<String, dynamic> json) {
    return BreakdownModel(
      ride: (json['ride'] as num).toDouble(),
      delivery: (json['delivery'] as num).toDouble(),
      tips: (json['tips'] as num).toDouble(),
      tolls: (json['tolls'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'ride': ride,
    'delivery': delivery,
    'tips': tips,
    'tolls': tolls,
  };
}

class JobStatsModel {
  final String jobHours;
  final double totalKms;
  final int jobsDone;

  JobStatsModel({
    required this.jobHours,
    required this.totalKms,
    required this.jobsDone,
  });

  factory JobStatsModel.fromJson(Map<String, dynamic> json) {
    return JobStatsModel(
      jobHours: json['jobHours'],
      totalKms: (json['totalKms'] as num).toDouble(),
      jobsDone: json['jobsDone'],
    );
  }

  Map<String, dynamic> toJson() => {
    'jobHours': jobHours,
    'totalKms': totalKms,
    'jobsDone': jobsDone,
  };
}
