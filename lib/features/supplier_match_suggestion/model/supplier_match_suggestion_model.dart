class SupplierMatchSuggestionClientModel {
  const SupplierMatchSuggestionClientModel({
    required this.userId,
    required this.supplierId,
    required this.name,
    required this.subtitle,
    required this.initials,
    required this.goal,
    required this.status,
  });

  final String userId;
  final String supplierId;
  final String name;
  final String subtitle;
  final String initials;
  final String goal;
  final String status;

  SupplierMatchSuggestionClientModel copyWith({
    String? userId,
    String? supplierId,
    String? name,
    String? subtitle,
    String? initials,
    String? goal,
    String? status,
  }) {
    return SupplierMatchSuggestionClientModel(
      userId: userId ?? this.userId,
      supplierId: supplierId ?? this.supplierId,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      initials: initials ?? this.initials,
      goal: goal ?? this.goal,
      status: status ?? this.status,
    );
  }
}

class SupplierMatchSuggestionResponseModel {
  const SupplierMatchSuggestionResponseModel({
    required this.status,
    required this.message,
    required this.userId,
    required this.supplierId,
    required this.supplierName,
    required this.matchedProducts,
    required this.recommendationSummary,
    required this.profileCompleteness,
    required this.completenessWarning,
    required this.totalProductsAnalysed,
    required this.matchQuality,
  });

  final bool status;
  final String message;
  final String userId;
  final String supplierId;
  final String supplierName;
  final List<SupplierMatchSuggestionItemModel> matchedProducts;
  final String recommendationSummary;
  final int profileCompleteness;
  final String completenessWarning;
  final int totalProductsAnalysed;
  final String matchQuality;

  factory SupplierMatchSuggestionResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final Map<String, dynamic> source =
        _firstNestedMap(json, <String>['data', 'result', 'response']) ?? json;
    final List<dynamic> rawProducts = _firstList(
      source,
      <String>[
        'matched_products',
        'matchedProducts',
        'products',
        'items',
        'recommendations',
      ],
      fallback: _firstList(
        json,
        <String>[
          'matched_products',
          'matchedProducts',
          'products',
          'items',
          'recommendations',
        ],
      ),
    );

    return SupplierMatchSuggestionResponseModel(
      status: _toBool(
        _firstValue(
              source,
              <String>['status', 'success', 'ok'],
            ) ??
            _firstValue(json, <String>['status', 'success', 'ok']) ??
            true,
      ),
      message: _readString(
        _firstValue(source, <String>['message', 'detail', 'error']) ??
            _firstValue(json, <String>['message', 'detail', 'error']),
      ),
      userId: _readString(
        _firstValue(source, <String>['user_id', 'userId']) ??
            _firstValue(json, <String>['user_id', 'userId']),
      ),
      supplierId: _readString(
        _firstValue(source, <String>['supplier_id', 'supplierId']) ??
            _firstValue(json, <String>['supplier_id', 'supplierId']),
      ),
      supplierName: _readString(
        _firstValue(
              source,
              <String>['supplier_name', 'supplierName', 'supplier'],
            ) ??
            _firstValue(
              json,
              <String>['supplier_name', 'supplierName', 'supplier'],
            ),
      ),
      matchedProducts: rawProducts
          .map(_asStringKeyedMap)
          .whereType<Map<String, dynamic>>()
          .map(SupplierMatchSuggestionItemModel.fromJson)
          .where((SupplierMatchSuggestionItemModel item) => item.id.isNotEmpty)
          .toList(growable: false),
      recommendationSummary: _readString(
        _firstValue(
              source,
              <String>[
                'recommendation_summary',
                'recommendationSummary',
                'summary',
              ],
            ) ??
            _firstValue(
              json,
              <String>[
                'recommendation_summary',
                'recommendationSummary',
                'summary',
              ],
            ),
      ),
      profileCompleteness: _toInt(
            _firstValue(
                  source,
                  <String>[
                    'profile_completeness',
                    'profileCompleteness',
                    'completeness',
                  ],
                ) ??
                _firstValue(
                  json,
                  <String>[
                    'profile_completeness',
                    'profileCompleteness',
                    'completeness',
                  ],
                ),
          ) ??
          0,
      completenessWarning: _readString(
        _firstValue(
              source,
              <String>['completeness_warning', 'completenessWarning'],
            ) ??
            _firstValue(
              json,
              <String>['completeness_warning', 'completenessWarning'],
            ),
      ),
      totalProductsAnalysed: _toInt(
            _firstValue(
                  source,
                  <String>[
                    'total_products_analysed',
                    'total_products_analyzed',
                    'products_analysed',
                    'products_analyzed',
                    'total_products',
                  ],
                ) ??
                _firstValue(
                  json,
                  <String>[
                    'total_products_analysed',
                    'total_products_analyzed',
                    'products_analysed',
                    'products_analyzed',
                    'total_products',
                  ],
                ),
          ) ??
          rawProducts.length,
      matchQuality: _readString(
        _firstValue(source, <String>['match_quality', 'matchQuality']) ??
            _firstValue(json, <String>['match_quality', 'matchQuality']),
      ),
    );
  }
}

class SupplierMatchSuggestionItemModel {
  const SupplierMatchSuggestionItemModel({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.redirectUrl,
    required this.matchScore,
    required this.matchReason,
    required this.healthBenefits,
    required this.warnings,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String price;
  final String imageUrl;
  final String redirectUrl;
  final int matchScore;
  final String matchReason;
  final List<String> healthBenefits;
  final List<String> warnings;

  factory SupplierMatchSuggestionItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> source =
        _firstNestedMap(json, <String>['product', 'item', 'data']) ?? json;

    return SupplierMatchSuggestionItemModel(
      id: _readString(_firstValue(source, <String>['product_id', 'id', 'uuid'])),
      title: _readString(
        _firstValue(source, <String>['name', 'product_name', 'title']),
      ),
      category: _readString(
        _firstValue(source, <String>['category', 'category_name', 'type']),
      ),
      description: _readString(
        _firstValue(source, <String>['description', 'details', 'body']),
      ),
      price: _readString(
        _firstValue(source, <String>['price', 'amount', 'sale_price']),
      ),
      imageUrl: _readString(
        _firstValue(source, <String>['image', 'image_url', 'thumbnail', 'photo']),
      ),
      redirectUrl: _normalizeUrl(
        _readString(
          _firstValue(source, <String>['redirect_url', 'url', 'link']),
        ),
      ),
      matchScore: _toInt(
            _firstValue(source, <String>['match_score', 'score', 'rank']),
          ) ??
          0,
      matchReason: _readString(
        _firstValue(source, <String>['match_reason', 'reason', 'why']),
      ),
      healthBenefits: _readStringList(
        _firstValue(
          source,
          <String>['health_benefits', 'healthBenefits', 'benefits'],
        ),
      ),
      warnings: _readStringList(
        _firstValue(source, <String>['warnings', 'warning_messages']),
      ),
    );
  }

  String get formattedPrice {
    final String raw = price.trim();
    if (raw.isEmpty) {
      return '';
    }

    final double? parsed = double.tryParse(raw.replaceAll(',', ''));
    if (parsed == null) {
      return raw;
    }

    return '\$${parsed.toStringAsFixed(parsed == parsed.roundToDouble() ? 0 : 2)}';
  }

  bool get hasImage => imageUrl.trim().isNotEmpty;

  bool get hasRedirectUrl => redirectUrl.trim().isNotEmpty;

  String get resolvedCategory {
    final String trimmed = category.trim();
    return trimmed.isNotEmpty ? trimmed : 'Supplement';
  }

  String get resolvedDescription {
    if (description.trim().isNotEmpty) {
      return description.trim();
    }
    if (matchReason.trim().isNotEmpty) {
      return matchReason.trim();
    }
    return 'AI generated match based on client profile and product fit.';
  }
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

Map<String, dynamic>? _firstNestedMap(
  Map<String, dynamic> json,
  List<String> keys,
) {
  for (final String key in keys) {
    final Map<String, dynamic>? nested = _asStringKeyedMap(json[key]);
    if (nested != null && nested.isNotEmpty) {
      return nested;
    }
  }

  return null;
}

dynamic _firstValue(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    if (json.containsKey(key)) {
      return json[key];
    }
  }

  return null;
}

List<dynamic> _firstList(
  Map<String, dynamic> json,
  List<String> keys, {
  List<dynamic> fallback = const <dynamic>[],
}) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value is List) {
      return value;
    }
  }

  return fallback;
}

String _readString(dynamic value) {
  final String text = (value ?? '').toString().trim();
  if (text.toLowerCase() == 'null') {
    return '';
  }
  return text;
}

List<String> _readStringList(dynamic value) {
  if (value is List) {
    return value
        .map(_readString)
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
  }

  if (value is String) {
    final String normalized = _readString(value);
    return normalized.isEmpty ? const <String>[] : <String>[normalized];
  }

  return const <String>[];
}

int? _toInt(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value.toString().trim());
}

bool _toBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }

  final String normalized = (value ?? '').toString().trim().toLowerCase();
  return normalized == 'true' ||
      normalized == '1' ||
      normalized == 'success' ||
      normalized == 'ok';
}

String _normalizeUrl(String value) {
  final String raw = value.trim();
  if (raw.isEmpty) {
    return '';
  }

  final Uri? parsed = Uri.tryParse(raw);
  if (parsed != null && parsed.hasScheme) {
    return raw;
  }

  return 'https://$raw';
}
