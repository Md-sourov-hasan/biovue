class ProjectionApiResponse {
  const ProjectionApiResponse({
    required this.userId,
    required this.projectionId,
    required this.projectionUrl,
    required this.route,
    required this.timeframe,
    required this.estimatedBmi,
    required this.estimatedWeight,
    required this.expectedChanges,
    required this.confidenceScore,
  });

  final int userId;
  final String projectionId;
  final String projectionUrl;
  final String route;
  final String timeframe;
  final String estimatedBmi;
  final String estimatedWeight;
  final List<String> expectedChanges;
  final double confidenceScore;

  String get displayRoute {
    final String raw = route.trim();
    if (raw.isEmpty) {
      return 'Projection';
    }

    return raw
        .replaceAll('-', ' ')
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .where((String item) => item.isNotEmpty)
        .map(
          (String item) =>
              '${item[0].toUpperCase()}${item.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  String get displayTimeframe =>
      timeframe.trim().isNotEmpty ? timeframe.trim() : '--';
  String get displayEstimatedBmi =>
      estimatedBmi.trim().isNotEmpty ? estimatedBmi.trim() : '--';
  String get displayEstimatedWeight =>
      estimatedWeight.trim().isNotEmpty ? estimatedWeight.trim() : '--';
  List<String> get displayExpectedChanges => expectedChanges;

  static ProjectionApiResponse? fromMap(
    Map<String, dynamic>? map, {
    String? fallbackProjectionId,
    String? fallbackRoute,
  }) {
    if (map == null) return null;

    final String projectionUrl = _firstNonEmptyString(
      <dynamic>[
        map['projection_url'],
        map['image'],
        map['image_url'],
        map['url'],
        map['output_url'],
        map['output_image'],
        map['generated_image'],
        map['generated_image_url'],
        map['projection_image'],
      ],
    );
    final String route = _firstNonEmptyString(
      <dynamic>[
        map['route'],
        map['label'],
        map['title'],
        map['name'],
        map['scenario'],
        fallbackRoute,
      ],
    );
    final String projectionId = _firstNonEmptyString(
      <dynamic>[
        map['projection_id'],
        map['id'],
        map['uuid'],
        map['slug'],
        route,
        fallbackProjectionId,
      ],
    );

    if (projectionUrl.isEmpty) {
      return null;
    }

    final List<String> expectedList = _normalizeExpectedChanges(
      map['expected_changes'] ??
          map['changes'] ??
          map['expectedChanges'] ??
          map['summary_points'] ??
          map['highlights'],
    );

    return ProjectionApiResponse(
      userId: _toInt(map['user_id']),
      projectionId: projectionId,
      projectionUrl: projectionUrl,
      route: route,
      timeframe: _firstNonEmptyString(
        <dynamic>[
          map['timeframe'],
          map['duration'],
          map['horizon'],
          map['time_horizon'],
        ],
      ),
      estimatedBmi: _firstNonEmptyString(
        <dynamic>[
          map['est_bmi'],
          map['estimated_bmi'],
          map['bmi'],
          map['estimatedBmi'],
        ],
      ),
      estimatedWeight: _firstNonEmptyString(
        <dynamic>[
          map['est_weight'],
          map['estimated_weight'],
          map['weight'],
          map['estimatedWeight'],
        ],
      ),
      expectedChanges: expectedList,
      confidenceScore: _toDouble(
        map['confidence_score'] ?? map['confidence'] ?? map['score'],
      ),
    );
  }
}

class CombinedProjectionApiResponse {
  const CombinedProjectionApiResponse({
    required this.projectionId,
    required this.userId,
    required this.sourceImage,
    required this.timeframe,
    required this.resolution,
    required this.createdAt,
    required this.currentLifestyleProjection,
    required this.futureGoalProjection,
    this.summary,
  });

  final String projectionId;
  final int userId;
  final String sourceImage;
  final String timeframe;
  final String resolution;
  final String createdAt;
  final ProjectionApiResponse? currentLifestyleProjection;
  final ProjectionApiResponse? futureGoalProjection;
  final ProjectionSummaryMetadata? summary;

  static CombinedProjectionApiResponse? fromMap(Map<String, dynamic>? map) {
    if (map == null) return null;

    final Map<String, dynamic>? projections = _asStringKeyedMap(
      map['projections'] ??
          map['projections_data'] ??
          map['scenarios'] ??
          map['results'],
    );

    final Map<String, dynamic> sharedFields = <String, dynamic>{
      'projection_id': map['projection_id'] ?? map['id'],
      'user_id': map['user_id'],
      'timeframe': map['timeframe'],
    };

    final String combinedProjectionId =
        (map['projection_id'] ?? map['id'] ?? '').toString();

    final Map<String, dynamic>? currentMap = _mergeProjectionFields(
      _firstNonNull(
        <dynamic>[
          projections?['current_lifestyle'],
          projections?['currentLifestyle'],
          projections?['current_lifestyle_projection'],
          projections?['current_projection'],
          projections?['current'],
          map['current_lifestyle'],
          map['currentLifestyle'],
          map['current_lifestyle_projection'],
          map['current_projection'],
          map['current'],
        ],
      ),
      sharedFields,
    );

    final Map<String, dynamic>? futureMap = _mergeProjectionFields(
      _firstNonNull(
        <dynamic>[
          projections?['future_goal'],
          projections?['futureGoal'],
          projections?['future_goal_projection'],
          projections?['future_projection'],
          projections?['guided'],
          projections?['biovue_guided'],
          projections?['improved_lifestyle'],
          map['future_goal'],
          map['futureGoal'],
          map['future_goal_projection'],
          map['future_projection'],
          map['guided'],
          map['biovue_guided'],
          map['improved_lifestyle'],
        ],
      ),
      sharedFields,
    );

    final ProjectionApiResponse? currentProjection =
        ProjectionApiResponse.fromMap(
      currentMap,
      fallbackProjectionId: combinedProjectionId.isNotEmpty
          ? '${combinedProjectionId}_current'
          : 'current_lifestyle',
      fallbackRoute: 'Current Lifestyle',
    );
    final ProjectionApiResponse? futureProjection =
        ProjectionApiResponse.fromMap(
      futureMap,
      fallbackProjectionId: combinedProjectionId.isNotEmpty
          ? '${combinedProjectionId}_future'
          : 'future_goal',
      fallbackRoute: 'BioVue Guided',
    );

    if (currentProjection == null && futureProjection == null) {
      return null;
    }

    return CombinedProjectionApiResponse(
      projectionId: combinedProjectionId,
      userId: _toInt(map['user_id']),
      sourceImage: _firstNonEmptyString(
        <dynamic>[
          map['source_image'],
          map['input_image'],
          map['baseline_image'],
          map['image'],
        ],
      ),
      timeframe: _firstNonEmptyString(
        <dynamic>[
          map['timeframe'],
          currentProjection?.timeframe,
          futureProjection?.timeframe,
        ],
      ),
      resolution: _firstNonEmptyString(
        <dynamic>[
          map['resolution'],
          map['quality'],
        ],
      ),
      createdAt: (map['created_at'] ?? '').toString(),
      currentLifestyleProjection: currentProjection,
      futureGoalProjection: futureProjection,
      summary: ProjectionSummaryMetadata.fromMap(
        _asStringKeyedMap(map['summary']),
      ),
    );
  }
}

class ProjectionSummaryMetadata {
  const ProjectionSummaryMetadata({
    required this.totalLatencySec,
    required this.totalCostUsd,
    required this.totalTokenCostUsd,
    required this.totalImageCostUsd,
    required this.totalTokensInput,
    required this.totalTokensOutput,
  });

  final double totalLatencySec;
  final double totalCostUsd;
  final double totalTokenCostUsd;
  final double totalImageCostUsd;
  final int totalTokensInput;
  final int totalTokensOutput;

  static ProjectionSummaryMetadata? fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return null;
    }

    return ProjectionSummaryMetadata(
      totalLatencySec: _toDouble(map['total_latency_sec']),
      totalCostUsd: _toDouble(map['total_cost_usd']),
      totalTokenCostUsd: _toDouble(map['total_token_cost_usd']),
      totalImageCostUsd: _toDouble(map['total_image_cost_usd']),
      totalTokensInput: _toInt(map['total_tokens_input']),
      totalTokensOutput: _toInt(map['total_tokens_output']),
    );
  }
}

class ProjectionGalleryResponse {
  const ProjectionGalleryResponse({
    required this.userId,
    required this.totalCount,
    required this.projections,
  });

  final int userId;
  final int totalCount;
  final List<CombinedProjectionApiResponse> projections;

  static ProjectionGalleryResponse? fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return null;
    }

    final dynamic rawProjections = map['projections'] ?? map['data'];
    final List<CombinedProjectionApiResponse> projections =
        rawProjections is List
            ? rawProjections
                .map(
                  (dynamic item) => CombinedProjectionApiResponse.fromMap(
                    _asStringKeyedMap(item),
                  ),
                )
                .whereType<CombinedProjectionApiResponse>()
                .toList()
            : <CombinedProjectionApiResponse>[];

    return ProjectionGalleryResponse(
      userId: _toInt(map['user_id']),
      totalCount: _toInt(map['total_count']) > 0
          ? _toInt(map['total_count'])
          : projections.length,
      projections: projections,
    );
  }
}

Map<String, dynamic>? _mergeProjectionFields(
  dynamic value,
  Map<String, dynamic> sharedFields,
) {
  final Map<String, dynamic>? scenario = _asStringKeyedMap(value);
  if (scenario == null) {
    return null;
  }

  return <String, dynamic>{
    ...sharedFields,
    ...scenario,
  };
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map(
      (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
    );
  }
  return null;
}

dynamic _firstNonNull(List<dynamic> values) {
  for (final dynamic value in values) {
    if (value != null) {
      return value;
    }
  }
  return null;
}

String _firstNonEmptyString(List<dynamic> values) {
  for (final dynamic value in values) {
    final String text = value?.toString().trim() ?? '';
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }
  return '';
}

List<String> _normalizeExpectedChanges(dynamic value) {
  if (value is List) {
    return value
        .map((dynamic item) => item.toString().trim())
        .where((String item) => item.isNotEmpty)
        .toList();
  }

  if (value is Map) {
    return value.values
        .map((dynamic item) => item.toString().trim())
        .where((String item) => item.isNotEmpty)
        .toList();
  }

  final String text = value?.toString().trim() ?? '';
  if (text.isEmpty || text.toLowerCase() == 'null') {
    return const <String>[];
  }

  return text
      .split(RegExp(r'[\n\r]+|•|;'))
      .map((String item) => item.trim())
      .where((String item) => item.isNotEmpty)
      .toList();
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _toDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}
