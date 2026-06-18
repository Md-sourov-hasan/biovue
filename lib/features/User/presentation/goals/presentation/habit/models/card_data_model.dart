class CardDataResponse {
  const CardDataResponse({
    required this.success,
    required this.data,
  });

  final bool success;
  final CardDataModel data;

  factory CardDataResponse.fromJson(Map<String, dynamic> json) {
    return CardDataResponse(
      success: json['success'] == true,
      data: CardDataModel.fromJson(
        json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : const <String, dynamic>{},
      ),
    );
  }
}

class CardDataModel {
  const CardDataModel({
    required this.consistencyMetrics,
  });

  final List<ConsistencyMetricModel> consistencyMetrics;

  factory CardDataModel.fromJson(Map<String, dynamic> json) {
    final rawMetrics = json['consistency_metrics'];
    final metrics = rawMetrics is List
        ? rawMetrics
            .whereType<Map>()
            .map(
              (item) => ConsistencyMetricModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList(growable: false)
        : const <ConsistencyMetricModel>[];

    return CardDataModel(
      consistencyMetrics: metrics,
    );
  }
}

class ConsistencyMetricModel {
  const ConsistencyMetricModel({
    required this.title,
    required this.avg,
    required this.status,
    required this.ratio,
  });

  final String title;
  final String avg;
  final String status;
  final String ratio;

  factory ConsistencyMetricModel.fromJson(Map<String, dynamic> json) {
    return ConsistencyMetricModel(
      title: (json['title'] ?? '').toString(),
      avg: (json['avg'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      ratio: (json['ratio'] ?? '').toString(),
    );
  }
}
