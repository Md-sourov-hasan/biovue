class UserOverviewChartModel {
  UserOverviewChartModel({
    required this.success,
    this.clientName,
    this.summary,
    this.healthOverview,
    required this.charts,
    this.consistency,
  });

  final bool success;
  final String? clientName;
  final ChartSummary? summary;
  final ChartHealthOverview? healthOverview;
  final List<ChartSeries> charts;
  final ChartConsistency? consistency;

  factory UserOverviewChartModel.fromJson(Map<String, dynamic> json) {
    print("Parsing UserOverviewChartModel: success=${json["success"]}");
    return UserOverviewChartModel(
      success: json["success"] ?? false,
      clientName: json["client_name"],
      summary: json["summary"] == null ? null : ChartSummary.fromJson(json["summary"]),
      healthOverview: json["health_overview"] == null
          ? null
          : ChartHealthOverview.fromJson(json["health_overview"]),
      charts: json["charts"] == null
          ? []
          : List<ChartSeries>.from(
              json["charts"]!.map((x) => ChartSeries.fromJson(x))),
      consistency: json["consistency"] == null
          ? null
          : ChartConsistency.fromJson(json["consistency"]),
    );
  }
}

class ChartSeries {
  ChartSeries({
    required this.label,
    required this.weight,
    required this.steps,
    required this.sleepHours,
    required this.nutrition,
  });

  final String label;
  final double? weight;
  final int steps;
  final double sleepHours;
  final ChartNutrition nutrition;

  factory ChartSeries.fromJson(Map<String, dynamic> json) => ChartSeries(
        label: json["label"]?.toString() ?? "",
        weight: json["weight"] == null
            ? null
            : (json["weight"] as num?)?.toDouble(),
        steps: (json["steps"] as num?)?.toInt() ?? 0,
        sleepHours: (json["sleep_hours"] as num?)?.toDouble() ?? 0.0,
        nutrition: ChartNutrition.fromJson(json["nutrition"] ?? {}),
      );
}

class ChartNutrition {
  ChartNutrition({
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  final double protein;
  final double carbs;
  final double fats;

  factory ChartNutrition.fromJson(Map<String, dynamic> json) => ChartNutrition(
        protein: (json["protein"] as num?)?.toDouble() ?? 0.0,
        carbs: (json["carbs"] as num?)?.toDouble() ?? 0.0,
        fats: (json["fats"] as num?)?.toDouble() ?? 0.0,
      );
}

class ChartConsistency {
  ChartConsistency({
    required this.sleep,
    required this.activity,
    required this.hydration,
    required this.nutrition,
  });

  final ConsistencyMetric sleep;
  final ConsistencyMetric activity;
  final ConsistencyMetric hydration;
  final ConsistencyMetric nutrition;

  factory ChartConsistency.fromJson(Map<String, dynamic> json) =>
      ChartConsistency(
        sleep: ConsistencyMetric.fromJson(json["sleep"] ?? {}),
        activity: ConsistencyMetric.fromJson(json["activity"] ?? {}),
        hydration: ConsistencyMetric.fromJson(json["hydration"] ?? {}),
        nutrition: ConsistencyMetric.fromJson(json["nutrition"] ?? {}),
      );
}

class ConsistencyMetric {
  ConsistencyMetric({
    required this.title,
    required this.avg,
    required this.percentage,
    required this.status,
  });

  final String title;
  final String avg;
  final int percentage;
  final String status;

  factory ConsistencyMetric.fromJson(Map<String, dynamic> json) =>
      ConsistencyMetric(
        title: json["title"]?.toString() ?? "",
        avg: json["avg"]?.toString() ?? "",
        percentage: (json["percentage"] as num?)?.toInt() ?? 0,
        status: json["status"]?.toString() ?? "",
      );
}

class ChartHealthOverview {
  ChartHealthOverview({
    required this.weight,
    this.bmi,
    required this.steps,
  });

  final ChartWeight weight;
  final ChartBmi? bmi;
  final ChartSteps steps;

  factory ChartHealthOverview.fromJson(Map<String, dynamic> json) =>
      ChartHealthOverview(
        weight: ChartWeight.fromJson(json["weight"] ?? {}),
        bmi: json["bmi"] == null ? null : ChartBmi.fromJson(json["bmi"]),
        steps: ChartSteps.fromJson(json["steps"] ?? {}),
      );
}

class ChartBmi {
  ChartBmi({
    required this.score,
    required this.target,
    required this.status,
  });

  final double score;
  final double target;
  final String status;

  factory ChartBmi.fromJson(Map<String, dynamic> json) => ChartBmi(
        score: (json["score"] as num?)?.toDouble() ?? 0.0,
        target: (json["target"] as num?)?.toDouble() ?? 0.0,
        status: json["status"]?.toString() ?? "",
      );
}

class ChartSteps {
  ChartSteps({
    required this.avg,
    required this.target,
  });

  final int avg;
  final int target;

  factory ChartSteps.fromJson(Map<String, dynamic> json) => ChartSteps(
        avg: (json["avg"] as num?)?.toInt() ?? 0,
        target: (json["target"] as num?)?.toInt() ?? 0,
      );
}

class ChartWeight {
  ChartWeight({
    required this.current,
    required this.target,
    required this.note,
  });

  final String current;
  final String target;
  final String note;

  factory ChartWeight.fromJson(Map<String, dynamic> json) => ChartWeight(
        current: json["current"]?.toString() ?? "",
        target: json["target"]?.toString() ?? "",
        note: json["note"]?.toString() ?? "",
      );
}

class ChartSummary {
  ChartSummary({
    required this.wellnessScore,
    required this.daysActive,
    required this.entriesCount,
  });

  final int wellnessScore;
  final String daysActive;
  final int entriesCount;

  factory ChartSummary.fromJson(Map<String, dynamic> json) => ChartSummary(
        wellnessScore: (json["wellness_score"] as num?)?.toInt() ?? 0,
        daysActive: json["days_active"]?.toString() ?? "",
        entriesCount: (json["entries_count"] as num?)?.toInt() ?? 0,
      );
}
